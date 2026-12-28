//
//  Ex_UILabel.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit.UILabel

public extension UILabel {
    /// 初始化：文本内容、字体大小、颜色、对齐方式
    /// - Parameters:
    ///   - text: 文本内容，默认nil
    ///   - font: 字体大小
    ///   - color: 字体颜色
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

    /// 初始化：文本内容
    /// - Parameter text: 文本内容
    convenience init(text: String?) {
        self.init()
        self.text = text
    }

    /// 初始化：文本内容,字体样式
    /// - Parameters:
    ///   - text: 文本内容
    ///   - style: 字体样式
    convenience init(text: String, style: UIFont.TextStyle) {
        self.init()
        font = UIFont.preferredFont(forTextStyle: style)
        self.text = text
    }

    /// 获取最佳大小
    func hm_getEstimatedSize(_ width: CGFloat = CGFloat.greatestFiniteMagnitude, height: CGFloat = CGFloat.greatestFiniteMagnitude) -> CGSize {
        return sizeThatFits(CGSize(width: width, height: height))
    }

    /// 获取最佳高度
    func hm_getEstimatedHeight() -> CGFloat {
        return sizeThatFits(CGSize(width: hm_width, height: CGFloat.greatestFiniteMagnitude)).height
    }

    /// 获取最佳宽度
    func hm_getEstimatedWidth() -> CGFloat {
        return sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: hm_height)).width
    }
}
