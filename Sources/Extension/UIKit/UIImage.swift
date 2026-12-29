//
//  UIImage.swift
//  HMCoreKit
//
//  UIImage 扩展：压缩、裁剪、缩放、旋转、着色与圆角（部分实现参考 SwifterSwift）
//  Created by huimin on 2019/9/26.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIImage {
    // MARK: - 属性

    /// JPEG（质量 1.0）编码后的字节数；编码失败返回 0
    var hm_bytesSize: Int {
        return jpegData(compressionQuality: 1)?.count ?? 0
    }

    /// JPEG（质量 1.0）编码后的大小，单位 KB
    var hm_kilobytesSize: Int {
        return hm_bytesSize / 1024
    }

    /// 始终以原始颜色渲染的图片（`.alwaysOriginal`）
    var hm_original: UIImage {
        return withRenderingMode(.alwaysOriginal)
    }

    /// 始终以模板色渲染的图片（`.alwaysTemplate`，可随 tintColor 着色）
    var hm_template: UIImage {
        return withRenderingMode(.alwaysTemplate)
    }

    /// 图片宽度（点，非像素）
    var hm_width: CGFloat {
        return size.width
    }

    /// 图片高度（点，非像素）
    var hm_height: CGFloat {
        return size.height
    }
}

public extension UIImage {
    // MARK: - 压缩

    /// 压缩为 JPEG 图片
    ///
    /// - Parameter quality: 压缩质量（0～1），0 压缩率最高、质量最差，1 质量最好，默认 0.5
    /// - Returns: 压缩后的图片；JPEG 编码失败时返回 `nil`
    func hm_compressed(quality: CGFloat = 0.5) -> UIImage? {
        guard let data = hm_compressedData(quality: quality) else { return nil }
        return UIImage(data: data)
    }

    /// 压缩为 JPEG 数据
    ///
    /// - Parameter quality: 压缩质量（0～1），默认 0.5
    /// - Returns: JPEG 数据；编码失败时返回 `nil`
    func hm_compressedData(quality: CGFloat = 0.5) -> Data? {
        return self.jpegData(compressionQuality: quality)
    }

    // MARK: - 裁剪

    /// 按指定矩形裁剪图片
    ///
    /// - Parameter rect: 裁剪区域（点坐标，内部按 `scale` 换算为像素）
    /// - Returns: 裁剪后的图片（保留原图 scale 与方向）；区域超出原图或裁剪失败时返回原图
    func hm_cropped(to rect: CGRect) -> UIImage {
        guard rect.size.width <= self.size.width && rect.size.height <= self.size.height else { return self }
        // cgImage是像素坐标，rect是点坐标，必须乘scale
        let pixelRect = CGRect(x: rect.origin.x * self.scale,
                               y: rect.origin.y * self.scale,
                               width: rect.size.width * self.scale,
                               height: rect.size.height * self.scale)
        guard let image: CGImage = self.cgImage?.cropping(to: pixelRect) else { return self }
        return UIImage(cgImage: image, scale: self.scale, orientation: self.imageOrientation)
    }

    // MARK: - 等比缩放

    /// 等比缩放到指定高度
    ///
    /// - Parameters:
    ///   - toHeight: 目标高度（点），必须大于 0 且为有限值
    ///   - opaque: 位图是否不透明，默认 `false`
    /// - Returns: 缩放后的图片；原图为空或目标值非法时返回 `nil`
    func hm_scaled(toHeight: CGFloat, opaque: Bool = false) -> UIImage? {
        // 原图为空或目标值非法时直接返回 nil，避免除零后尺寸变 inf 导致创建上下文异常
        guard self.size.width > 0, self.size.height > 0, toHeight > 0, toHeight.isFinite else { return nil }
        let scale = toHeight / self.size.height
        let newWidth = self.size.width * scale
        UIGraphicsBeginImageContextWithOptions(CGSize(width: newWidth, height: toHeight), opaque, self.scale)
        self.draw(in: CGRect(x: 0, y: 0, width: newWidth, height: toHeight))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage
    }

    /// 等比缩放到指定宽度
    ///
    /// - Parameters:
    ///   - toWidth: 目标宽度（点），必须大于 0 且为有限值
    ///   - opaque: 位图是否不透明，默认 `false`
    /// - Returns: 缩放后的图片；原图为空或目标值非法时返回 `nil`
    func hm_scaled(toWidth: CGFloat, opaque: Bool = false) -> UIImage? {
        guard self.size.width > 0, self.size.height > 0, toWidth > 0, toWidth.isFinite else { return nil }
        let scale = toWidth / self.size.width
        let newHeight = self.size.height * scale
        UIGraphicsBeginImageContextWithOptions(CGSize(width: toWidth, height: newHeight), opaque, self.scale)
        self.draw(in: CGRect(x: 0, y: 0, width: toWidth, height: newHeight))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage
    }

    // MARK: - 旋转

    /// 按角度旋转图片（画布自动扩展为旋转后的包围矩形）
    ///
    /// ```swift
    /// image.hm_rotated(by: Measurement(value: 180, unit: .degrees))
    /// ```
    ///
    /// - Parameter angle: 旋转角度（`Measurement<UnitAngle>`）
    /// - Returns: 旋转后的图片（保留原图 scale，避免 Retina 屏模糊）；上下文创建失败时返回 `nil`
    @available(iOS 10.0, tvOS 10.0, watchOS 3.0, *)
    func hm_rotated(by angle: Measurement<UnitAngle>) -> UIImage? {
        let radians = CGFloat(angle.converted(to: .radians).value)
        let destRect = CGRect(origin: .zero, size: self.size)
            .applying(CGAffineTransform(rotationAngle: radians))
        let roundedDestRect = CGRect(x: destRect.origin.x.rounded(),
                                     y: destRect.origin.y.rounded(),
                                     width: destRect.width.rounded(),
                                     height: destRect.height.rounded())
        // 用原图 scale，避免 Retina 屏旋转后模糊；defer 保证任何路径都关闭上下文
        UIGraphicsBeginImageContextWithOptions(roundedDestRect.size, false, self.scale)
        defer {
            UIGraphicsEndImageContext()
        }
        guard let contextRef = UIGraphicsGetCurrentContext() else { return nil }
        contextRef.translateBy(x: roundedDestRect.width / 2, y: roundedDestRect.height / 2)
        contextRef.rotate(by: radians)
        self.draw(in: CGRect(origin: CGPoint(x: -self.size.width / 2,
                                             y: -self.size.height / 2),
                             size: self.size))
        return UIGraphicsGetImageFromCurrentImageContext()
    }

    /// 按弧度旋转图片（画布自动扩展为旋转后的包围矩形）
    ///
    /// - Parameter radians: 旋转弧度
    /// - Returns: 旋转后的图片（保留原图 scale）；上下文创建失败时返回 `nil`
    func hm_rotated(by radians: CGFloat) -> UIImage? {
        let destRect = CGRect(origin: .zero, size: self.size)
            .applying(CGAffineTransform(rotationAngle: radians))
        let roundedDestRect = CGRect(x: destRect.origin.x.rounded(),
                                     y: destRect.origin.y.rounded(),
                                     width: destRect.width.rounded(),
                                     height: destRect.height.rounded())
        UIGraphicsBeginImageContextWithOptions(roundedDestRect.size, false, self.scale)
        defer {
            UIGraphicsEndImageContext()
        }
        guard let contextRef = UIGraphicsGetCurrentContext() else { return nil }
        contextRef.translateBy(x: roundedDestRect.width / 2, y: roundedDestRect.height / 2)
        contextRef.rotate(by: radians)
        self.draw(in: CGRect(origin: CGPoint(x: -self.size.width / 2,
                                             y: -self.size.height / 2),
                             size: self.size))
        return UIGraphicsGetImageFromCurrentImageContext()
    }

    // MARK: - 着色

    /// 以原图为蒙版填充指定颜色（保留原图的 alpha 形状）
    ///
    /// - Parameter color: 填充颜色
    /// - Returns: 着色后的图片；缺少 `cgImage` 或渲染失败时返回原图
    func hm_filled(withColor color: UIColor) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
        defer {
            UIGraphicsEndImageContext()
        }
        color.setFill()
        guard let context = UIGraphicsGetCurrentContext() else { return self }
        context.translateBy(x: 0, y: self.size.height)
        context.scaleBy(x: 1.0, y: -1.0)
        context.setBlendMode(CGBlendMode.normal)
        let rect = CGRect(x: 0, y: 0, width: self.size.width, height: self.size.height)
        guard let mask = self.cgImage else { return self }
        context.clip(to: rect, mask: mask)
        context.fill(rect)
        return UIGraphicsGetImageFromCurrentImageContext() ?? self
    }

    /// 按混合模式为图片着色（默认 `.destinationIn`，即保留原图 alpha 的染色）
    ///
    /// - Parameters:
    ///   - color: 目标颜色
    ///   - blendMode: 混合模式，默认 `.destinationIn`
    /// - Returns: 着色后的图片；渲染失败时返回原图
    func hm_tint(_ color: UIColor, blendMode: CGBlendMode = .destinationIn) -> UIImage {
        let drawRect = CGRect(x: 0.0, y: 0.0, width: self.size.width, height: self.size.height)
        UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
        defer {
            UIGraphicsEndImageContext()
        }
        let context = UIGraphicsGetCurrentContext()
        color.setFill()
        context?.fill(drawRect)
        self.draw(in: drawRect, blendMode: blendMode, alpha: 1.0)
        return UIGraphicsGetImageFromCurrentImageContext() ?? self
    }

    // MARK: - 圆角

    /// 生成圆角图片
    ///
    /// - Parameter radius: 圆角半径；传 `nil`、负数或超过宽高较小值一半时按圆形（最大半径）处理
    /// - Returns: 圆角图片；渲染失败时返回 `nil`
    func hm_withRoundedCorners(radius: CGFloat? = nil) -> UIImage? {
        let maxRadius = min(self.size.width, self.size.height) / 2
        let cornerRadius: CGFloat
        if let radius = radius, radius > 0 && radius <= maxRadius {
            cornerRadius = radius
        } else {
            cornerRadius = maxRadius
        }
        UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
        let rect = CGRect(origin: .zero, size: self.size)
        UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius).addClip()
        self.draw(in: rect)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
}

public extension UIImage {
    // MARK: - 初始化

    /// 创建纯色图片
    ///
    /// - Parameters:
    ///   - color: 填充颜色
    ///   - size: 图片尺寸
    convenience init(color: UIColor, size: CGSize) {
        UIGraphicsBeginImageContextWithOptions(size, false, 1)
        defer {
            UIGraphicsEndImageContext()
        }
        color.setFill()
        UIRectFill(CGRect(origin: .zero, size: size))
        guard let aCgImage = UIGraphicsGetImageFromCurrentImageContext()?.cgImage else {
            self.init()
            return
        }
        self.init(cgImage: aCgImage)
    }
}

public extension String {
    /// 以字符串作为图片名，从主 bundle 加载图片；不存在时返回 `nil`
    func hm_toImage() -> UIImage? {
        return UIImage(named: self)
    }
}
