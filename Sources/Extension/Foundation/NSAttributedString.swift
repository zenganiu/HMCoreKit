//
//  NSAttributedString.swift
//  HMCoreKit
//
//  NSAttributedString 扩展：便利初始化、尺寸计算与样式设置
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension NSAttributedString {
    // MARK: - 便利初始化

    /// 以指定字体和颜色创建富文本
    ///
    /// - Parameters:
    ///   - string: 文本内容
    ///   - font: 字体，默认系统 17pt
    ///   - textColor: 文本颜色，默认黑色
    convenience init(string: String,
                     font: UIFont = .systemFont(ofSize: 17),
                     textColor: UIColor = .black) {
        self.init(string: string,
                  attributes: [NSAttributedString.Key.font: font,
                               NSAttributedString.Key.foregroundColor: textColor]
        )
    }
}

public extension NSAttributedString {
    // MARK: - 尺寸计算

    /// 计算限制最大宽度时文本的高度（向上取整）
    ///
    /// - Parameter maxWidth: 最大宽度
    /// - Returns: 文本高度
    func hm_height(maxWidth: CGFloat) -> CGFloat {
        let h = boundingRect(with: .init(width: maxWidth, height: CGFloat.greatestFiniteMagnitude), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height
        return ceil(h)
    }

    /// 计算限制最大高度时文本的宽度（向上取整）
    ///
    /// - Parameter maxHeight: 最大高度
    /// - Returns: 文本宽度
    func hm_width(maxHeight: CGFloat) -> CGFloat {
        let w = boundingRect(with: .init(width: CGFloat.greatestFiniteMagnitude, height: maxHeight), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).width
        return ceil(w)
    }

    // MARK: - 整体样式

    /// 为全部文本添加单下划线
    ///
    /// - Returns: 添加样式后的新富文本，原对象不变
    func hm_underline() -> NSAttributedString {
        guard let copy = self.mutableCopy() as? NSMutableAttributedString else { return self }
        let range = (string as NSString).range(of: string)
        copy.addAttributes([NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue], range: range)
        return copy
    }

    /// 将全部文本字体设置为斜体（保留原有字体族与字号，逐段处理不同字体）
    ///
    /// - Note: 原字体不支持斜体 trait 时，退回系统斜体并保留字号
    /// - Returns: 添加样式后的新富文本，原对象不变
    func hm_italic() -> NSAttributedString {
        guard let copy = self.mutableCopy() as? NSMutableAttributedString else { return self }
        let fullRange = NSRange(location: 0, length: copy.length)
        // 先收集再统一写入：官方不建议在 enumerateAttribute 枚举过程中修改同一对象的属性
        var pendingFonts: [(range: NSRange, font: UIFont)] = []
        copy.enumerateAttribute(.font, in: fullRange, options: []) { value, range, _ in
            let baseFont = (value as? UIFont) ?? UIFont.systemFont(ofSize: UIFont.systemFontSize)
            let traits = baseFont.fontDescriptor.symbolicTraits.union(.traitItalic)
            let newFont: UIFont
            if let descriptor = baseFont.fontDescriptor.withSymbolicTraits(traits) {
                newFont = UIFont(descriptor: descriptor, size: baseFont.pointSize)
            } else {
                // 该字体不支持斜体trait时，退回系统斜体但保留字号
                newFont = UIFont.italicSystemFont(ofSize: baseFont.pointSize)
            }
            pendingFonts.append((range, newFont))
        }
        for item in pendingFonts {
            copy.addAttribute(.font, value: item.font, range: item.range)
        }
        return copy
    }

    /// 为全部文本添加单删除线
    ///
    /// - Returns: 添加样式后的新富文本，原对象不变
    func hm_strikethrough() -> NSAttributedString {
        guard let copy = self.mutableCopy() as? NSMutableAttributedString else { return self }
        let range = (string as NSString).range(of: string)
        let attributes = [
            NSAttributedString.Key.strikethroughStyle: NSNumber(value: NSUnderlineStyle.single.rawValue as Int)]
        copy.addAttributes(attributes, range: range)
        return copy
    }

    /// 设置全部文本的颜色
    ///
    /// - Parameter color: 文本颜色
    /// - Returns: 添加样式后的新富文本，原对象不变
    func hm_color(_ color: UIColor) -> NSAttributedString {
        guard let copy = self.mutableCopy() as? NSMutableAttributedString else { return self }
        let range = (string as NSString).range(of: string)
        copy.addAttributes([NSAttributedString.Key.foregroundColor: color], range: range)
        return copy
    }

    // MARK: - 按 NSRange 设置样式

    /// 按 NSRange 数组为对应文本设置属性
    ///
    /// - Parameters:
    ///   - ranges: NSRange 数组；`NSNotFound`、负数或越界的 range 会被跳过，不会抛异常
    ///   - attributes: 需要设置的属性字典
    /// - Returns: 添加样式后的新富文本，原对象不变
    func hm_addAttribute(ranges: [NSRange],
                         attributes: [NSAttributedString.Key: Any]) -> NSAttributedString {
        guard let copy = self.mutableCopy() as? NSMutableAttributedString else { return self }
        for range in ranges {
            // 越界 range 会抛 NSRangeException 直接崩溃，这里过滤非法值
            guard range.location != NSNotFound, range.location >= 0, range.length >= 0,
                  NSMaxRange(range) <= copy.length else { continue }
            copy.addAttributes(attributes, range: range)
        }
        return copy
    }

    /// 按 NSRange 数组为对应文本设置字体和颜色（传 `nil` 的属性不修改）
    ///
    /// - Parameters:
    ///   - ranges: NSRange 数组，非法 range 会被跳过
    ///   - font: 字体，默认 `nil` 表示不修改
    ///   - textColor: 文本颜色，默认 `nil` 表示不修改
    /// - Returns: 添加样式后的新富文本；两个属性都为 `nil` 时返回原对象
    func hm_addAttribute(ranges: [NSRange],
                         font: UIFont? = nil,
                         textColor: UIColor? = nil) -> NSAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [:]
        // 必须判空后再写入：直接把可选值赋给 [Key: Any] 会把 Optional.none 当成属性值，渲染时可能崩溃
        if let font = font {
            attributes[NSAttributedString.Key.font] = font
        }
        if let textColor = textColor {
            attributes[NSAttributedString.Key.foregroundColor] = textColor
        }
        guard !attributes.isEmpty else { return self }
        return hm_addAttribute(ranges: ranges, attributes: attributes)
    }

    // MARK: - 按正则设置样式

    /// 按正则表达式为所有匹配文本设置属性
    ///
    /// - Parameters:
    ///   - regex: 正则表达式；非法正则不做任何修改
    ///   - attributes: 需要设置的属性字典
    /// - Returns: 添加样式后的新富文本，原对象不变
    func hm_addAttribute(regex: String,
                         attributes: [NSAttributedString.Key: Any]) -> NSAttributedString {
        guard let copy = self.mutableCopy() as? NSMutableAttributedString else { return self }
        let ranges = copy.string.hm_findForRegexInRange(regex)
        for range in ranges {
            copy.addAttributes(attributes, range: range)
        }
        return copy
    }

    /// 按正则表达式为所有匹配文本设置字体和颜色（传 `nil` 的属性不修改）
    ///
    /// - Parameters:
    ///   - regex: 正则表达式；非法正则不做任何修改
    ///   - font: 字体，默认 `nil` 表示不修改
    ///   - textColor: 文本颜色，默认 `nil` 表示不修改
    /// - Returns: 添加样式后的新富文本；两个属性都为 `nil` 时返回原对象
    func hm_addAttribute(regex: String,
                         font: UIFont? = nil,
                         textColor: UIColor? = nil) -> NSAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [:]
        // 同 hm_addAttribute(ranges:font:textColor:)：nil 不能写入属性字典
        if let font = font {
            attributes[NSAttributedString.Key.font] = font
        }
        if let textColor = textColor {
            attributes[NSAttributedString.Key.foregroundColor] = textColor
        }
        guard !attributes.isEmpty else { return self }
        return hm_addAttribute(regex: regex, attributes: attributes)
    }
}
