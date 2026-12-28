//
//  Ex_UIImageView.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//
import UIKit

private enum HMDownloadAssociatedKeys {
    static var taskKey: UInt8 = 0
    static var tokenKey: UInt8 = 0
}

private extension UIImageView {
    var hm_downloadTask: URLSessionDataTask? {
        get { objc_getAssociatedObject(self, &HMDownloadAssociatedKeys.taskKey) as? URLSessionDataTask }
        set { objc_setAssociatedObject(self, &HMDownloadAssociatedKeys.taskKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    var hm_downloadToken: String? {
        get { objc_getAssociatedObject(self, &HMDownloadAssociatedKeys.tokenKey) as? String }
        set { objc_setAssociatedObject(self, &HMDownloadAssociatedKeys.tokenKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

public extension UIImageView {
    /// 便利初始化方法
    /// - Parameters:
    ///   - aImage: UIImage
    ///   - mode: 显示方式，默认scaleAspectFill
    convenience init(aImage: UIImage?, mode: UIView.ContentMode = .scaleAspectFill) {
        self.init(image: aImage)
        contentMode = mode
    }

    // MARK: - 下载图片

    /// 下载图片
    ///
    /// 重复调用会取消上一次未完成的请求；回调统一在主线程执行，且只回调最新一次请求的结果，
    /// 避免 cell 复用后旧请求的图片覆盖新图。
    /// - Parameter url: url
    /// - Parameter contentMode: 显示方式
    /// - Parameter placeholder: 占位图
    /// - Parameter session: 发起请求的 URLSession，默认 `.shared`（便于单元测试注入）
    /// - Parameter completionHandler: 完成后回调（主线程）
    func hm_download(
        from url: URL,
        contentMode: UIView.ContentMode = .scaleAspectFit,
        placeholder: UIImage? = nil,
        session: URLSession = .shared,
        completionHandler: ((UIImage?) -> Void)? = nil) {
        // 取消上一次未完成的请求
        hm_downloadTask?.cancel()
        let token = UUID().uuidString
        hm_downloadToken = token

        image = placeholder
        self.contentMode = contentMode
        let task = session.dataTask(with: url) { [weak self] data, response, _ in
            let downloadedImage: UIImage? = {
                guard
                    let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                    let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                    let data = data,
                    let image = UIImage(data: data)
                else {
                    return nil
                }
                return image
            }()
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.hm_downloadToken == token else { return }
                self.hm_downloadTask = nil
                if let downloadedImage = downloadedImage {
                    self.image = downloadedImage
                }
                completionHandler?(downloadedImage)
            }
        }
        hm_downloadTask = task
        task.resume()
    }

    // MARK: - 模糊

    /// 模糊
    /// - Parameter style: 风格
    func hm_blur(withStyle style: UIBlurEffect.Style = .light) {
        let blurEffect = UIBlurEffect(style: style)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        blurEffectView.frame = bounds
        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight] // for supporting device rotation
        addSubview(blurEffectView)
        clipsToBounds = true
    }

    // MARK: - 获取模糊图片

    /// 获取模糊图片
    /// - Parameter style: 风格
    @discardableResult
    func hm_blurred(withStyle style: UIBlurEffect.Style = .light) -> UIImageView {
        let imgView = self
        imgView.hm_blur(withStyle: style)
        return imgView
    }
}
