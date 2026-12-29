//
//  UILabel.swift
//  HMCoreKit
//
//  UILabel 扩展：便利初始化与尺寸估算
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit.UILabel

public extension UILabel {
    // MARK: - 便利初始化

    /// 以文本、字体、颜色和对齐方式创建 Label
    ///
    /// - Parameters:
    ///   - text: 文本内容，默认 `nil`
    ///   - font: 字体
    ///   - color: 文本颜色
    ///   - alignment: 对齐方式
    convenience init(text: String? = nil,
                     font: UIFont,
                     color: UIColor,
                     alignment: NSTextAlignment) {
        self.init()
        self.font = font
        textColor = color
        textAlignment = alignment
        self.text = text
    }

    /// 以文本创建 Label（其余属性使用系统默认值）
    ///
    /// - Parameter text: 文本内容
    convenience init(text: String?) {
        self.init()
        self.text = text
    }

    /// 以文本和系统动态字体样式创建 Label
    ///
    /// - Parameters:
    ///   - text: 文本内容
    ///   - style: 系统字体样式（如 `.body`、`.headline`），支持动态字体
    convenience init(text: String, style: UIFont.TextStyle) {
        self.init()
        font = UIFont.preferredFont(forTextStyle: style)
        self.text = text
    }

    // MARK: - 尺寸估算

    /// 估算在指定宽高约束下的最佳尺寸（`sizeThatFits`）
    ///
    /// - Note: 需要按宽度换行时，请先将 `numberOfLines` 设为 0，默认单行不会换行
    /// - Parameters:
    ///   - width: 最大宽度，默认不限制
    ///   - height: 最大高度，默认不限制
    /// - Returns: 最佳尺寸
    func hm_getEstimatedSize(_ width: CGFloat = CGFloat.greatestFiniteMagnitude, height: CGFloat = CGFloat.greatestFiniteMagnitude) -> CGSize {
        return sizeThatFits(CGSize(width: width, height: height))
    }

    /// 以当前 frame 宽度为约束估算最佳高度
    func hm_getEstimatedHeight() -> CGFloat {
        return sizeThatFits(CGSize(width: hm_width, height: CGFloat.greatestFiniteMagnitude)).height
    }

    /// 以当前 frame 高度为约束估算最佳宽度
    func hm_getEstimatedWidth() -> CGFloat {
        return sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: hm_height)).width
    }
}
