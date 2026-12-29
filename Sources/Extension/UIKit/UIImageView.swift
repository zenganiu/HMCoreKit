//
//  UIImageView.swift
//  HMCoreKit
//
//  UIImageView 扩展：便利初始化、图片下载与模糊效果
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//
import UIKit

private enum HMDownloadAssociatedKeys {
    static var taskKey: UInt8 = 0
    static var tokenKey: UInt8 = 0
}

private extension UIImageView {
    /// 当前下载任务，用于重复调用时取消上一次请求
    var hm_downloadTask: URLSessionDataTask? {
        get { objc_getAssociatedObject(self, &HMDownloadAssociatedKeys.taskKey) as? URLSessionDataTask }
        set { objc_setAssociatedObject(self, &HMDownloadAssociatedKeys.taskKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 本次请求的标识，用于只响应最新一次请求的回调
    var hm_downloadToken: String? {
        get { objc_getAssociatedObject(self, &HMDownloadAssociatedKeys.tokenKey) as? String }
        set { objc_setAssociatedObject(self, &HMDownloadAssociatedKeys.tokenKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

public extension UIImageView {
    // MARK: - 便利初始化

    /// 以图片和内容模式创建 ImageView
    ///
    /// - Parameters:
    ///   - aImage: 图片
    ///   - mode: 内容模式，默认 `.scaleAspectFill`
    convenience init(aImage: UIImage?, mode: UIView.ContentMode = .scaleAspectFill) {
        self.init(image: aImage)
        contentMode = mode
    }

    // MARK: - 下载图片

    /// 下载并展示网络图片
    ///
    /// - Note:
    ///   - 重复调用会取消上一次未完成的请求；
    ///   - 回调统一在主线程执行，且只回调最新一次请求的结果，避免 Cell 复用后旧图覆盖新图；
    ///   - 仅接受 HTTP 200 且 MIME 为 `image/*` 的响应，否则按失败处理。
    /// - Parameters:
    ///   - url: 图片地址
    ///   - contentMode: 内容模式，默认 `.scaleAspectFit`
    ///   - placeholder: 占位图，下载期间展示
    ///   - session: 发起请求的 `URLSession`，默认 `.shared`（便于单元测试注入）
    ///   - completionHandler: 完成回调（主线程），参数为下载成功的图片，失败为 `nil`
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

    // MARK: - 模糊效果

    /// 在视图上叠加一层模糊效果视图（`UIVisualEffectView`，尺寸随 bounds 自适应）
    ///
    /// - Parameter style: 模糊风格，默认 `.light`
    func hm_blur(withStyle style: UIBlurEffect.Style = .light) {
        let blurEffect = UIBlurEffect(style: style)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        blurEffectView.frame = bounds
        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight] // for supporting device rotation
        addSubview(blurEffectView)
        clipsToBounds = true
    }

    /// 叠加模糊效果并返回自身，便于链式调用
    ///
    /// - Parameter style: 模糊风格，默认 `.light`
    /// - Returns: 当前 ImageView 自身
    @discardableResult
    func hm_blurred(withStyle style: UIBlurEffect.Style = .light) -> UIImageView {
        let imgView = self
        imgView.hm_blur(withStyle: style)
        return imgView
    }
}
