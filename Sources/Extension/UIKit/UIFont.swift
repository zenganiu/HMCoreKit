//
//  UIFont.swift
//  HMCoreKit
//
//  UIFont 扩展：按字族与字重创建字体
//  Created by huimin on 2019/9/25.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// 字体字重/变体，拼接在字族名之后（如 `HelveticaNeue-Medium`）
public enum URFontType: String {
    case None = ""
    case Regular
    case Bold
    case DemiBold
    case Light
    case UltraLight
    case Italic
    case Thin
    case Book
    case Roman
    case Medium
    case MediumItalic
    case CondensedMedium
    case CondensedExtraBold
    case SemiBold
    case BoldItalic
    case Heavy
}

/// 内置字体字族名（rawValue 即系统 PostScript 字族名）
public enum URFontName: String {
    case HelveticaNeue
    case Helvetica
    case Futura
    case Menlo
    case Avenir
    case AvenirNext
    case Didot
    case AmericanTypewriter
    case Baskerville
    case Geneva
    case GillSans
    case SanFranciscoDisplay
    case Seravek
}

public extension UIFont {
    // MARK: - 字体创建

    /// 按字族、字重和字号创建字体
    ///
    /// 依次尝试 `"字族-字重"` → `"字族"` → `"字族-Regular"`，全部失败返回 `nil`
    ///
    /// - Parameters:
    ///   - name: 字族
    ///   - type: 字重/变体
    ///   - size: 字号
    /// - Returns: 字体实例；三种候选都不存在时返回 `nil`
    static func hm_font(_ name: URFontName, type: URFontType, size: CGFloat) -> UIFont? {
        // 优先尝试 字族-字重，如 HelveticaNeue-Medium
        let fontName = name.rawValue + "-" + type.rawValue
        if let font = UIFont(name: fontName, size: size) {
            return font
        }

        // 该字族没有对应字重时，退回不带字重的字族名
        let fontNameNone = name.rawValue
        if let font = UIFont(name: fontNameNone, size: size) {
            return font
        }

        // 再退回 字族-Regular
        let fontNameRegular = name.rawValue + "-" + "Regular"
        if let font = UIFont(name: fontNameRegular, size: size) {
            return font
        }
        return nil
    }
}
