//
//  UIColor.swift
//  HMCoreKit
//
//  UIColor 扩展：随机色、纯色图片、Hex 转换与初始化
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIColor {
    // MARK: - 随机色

    /// 生成随机颜色（RGB 各通道随机，alpha 固定为 1）
    static func hm_random() -> UIColor {
        return UIColor(red: CGFloat(arc4random_uniform(256)) / 255.0,
                       green: CGFloat(arc4random_uniform(256)) / 255.0,
                       blue: CGFloat(arc4random_uniform(256)) / 255.0,
                       alpha: 1.0)
    }

    // MARK: - 转换

    /// 将颜色渲染为 1×1 的纯色图片
    ///
    /// - Returns: 纯色图片；图形上下文创建失败时返回 `nil`
    func hm_toImage() -> UIImage? {
        let rect = CGRect(x: 0, y: 0, width: 1, height: 1)
        UIGraphicsBeginImageContext(rect.size)
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(self.cgColor)
        context?.fill(rect)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }

    /// 转换为 Hex 字符串（不含 alpha），例如 `"#ff8800"`
    ///
    /// - Note: 通道值四舍五入而非截断；灰度色自动扩展为 RGB；无法转换的色彩空间（如图案色）回退为 `"#ffffff"`
    func hm_toHexStr() -> String {
        guard let components = self.cgColor.components, !components.isEmpty else {
            return "#ffffff"
        }
        let r: CGFloat
        let g: CGFloat
        let b: CGFloat
        switch components.count {
        case 1:
            // 灰度色（只有白度）
            r = components[0]; g = components[0]; b = components[0]
        case 2:
            // 灰度色（白度 + 透明度）
            r = components[0]; g = components[0]; b = components[0]
        case 3:
            r = components[0]; g = components[1]; b = components[2]
        case 4:
            // RGB + 透明度
            r = components[0]; g = components[1]; b = components[2]
        default:
            // 其它色彩空间（如 CMYK、图案色）尝试转到 RGB，转不了回退白色
            var rr: CGFloat = 1, gg: CGFloat = 1, bb: CGFloat = 1, aa: CGFloat = 1
            guard self.getRed(&rr, green: &gg, blue: &bb, alpha: &aa) else {
                return "#ffffff"
            }
            r = rr; g = gg; b = bb
        }
        func hex(_ value: CGFloat) -> String {
            let clamped = min(max(value, 0), 1)
            // 四舍五入而不是截断，避免 0.5 变成 7f
            return String(format: "%02x", Int((clamped * 255).rounded()))
        }
        return "#\(hex(r))\(hex(g))\(hex(b))"
    }
}

public extension UIColor {
    // MARK: - 初始化

    /// 以 0～255 的 RGB 分量创建颜色
    ///
    /// - Parameters:
    ///   - r: 红色分量（0～255）
    ///   - g: 绿色分量（0～255）
    ///   - b: 蓝色分量（0～255）
    ///   - a: 透明度（0～1）
    convenience init(r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        self.init(red: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
    }

    /// 以十六进制字符串创建颜色（已废弃，请使用 ``init(hexStr:)``）
    @available(*, deprecated, renamed: "init(hexStr:)", message: "请使用 init(hexStr:)，支持 fff/ffffff/ffffffff，可带 # 前缀")
    convenience init(hex: String) {
        self.init(hexStr: hex)
    }

    /// 以十六进制字符串和指定透明度创建颜色（已废弃，请使用 ``init(hexStr:)``）
    @available(*, deprecated, message: "请使用 init(hexStr:)，支持 fff/ffffff/ffffffff，可带 # 前缀；8位十六进制末两位即透明度")
    convenience init(hex: String, alpha: CGFloat) {
        var hexWithoutSymbol = hex
        if hexWithoutSymbol.hasPrefix("#") {
            hexWithoutSymbol = hex.hm_subString(start: 1, length: hex.count - 1)
        }
        let scanner = Scanner(string: hexWithoutSymbol)
        var hexInt: UInt32 = 0x0
        scanner.scanHexInt32(&hexInt)
        var r: UInt32 = 255, g: UInt32 = 255, b: UInt32 = 255
        switch hexWithoutSymbol.count {
        case 3: // #RGB
            r = ((hexInt >> 4) & 0xF0 | (hexInt >> 8) & 0x0F)
            g = ((hexInt >> 0) & 0xF0 | (hexInt >> 4) & 0x0F)
            b = ((hexInt << 4) & 0xF0 | hexInt & 0x0F)
            break
        case 6: // #RRGGBB
            r = (hexInt >> 16) & 0xFF
            g = (hexInt >> 8) & 0xFF
            b = hexInt & 0xFF
            break
        default:
            break
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: alpha)
    }

    /// 以十六进制字符串创建颜色
    ///
    /// 支持以下格式，`#` 前缀可有可无，忽略首尾空白：
    /// - 3 位 RGB：`fff`、`#f0a`（每位重复扩展，如 f → ff）
    /// - 6 位 RRGGBB：`ffffff`、`#FF00AA`
    /// - 8 位 RRGGBBAA：`ffffffff`、`#FF00AA80`（末两位为透明度）
    ///
    /// - Parameter hexStr: 十六进制颜色字符串；非法输入（含非十六进制字符、长度不是 3/6/8 位）回退为白色
    convenience init(hexStr: String) {
        let trimmed = hexStr.trimmingCharacters(in: .whitespacesAndNewlines)
        let hex = trimmed.hasPrefix("#") ? String(trimmed.dropFirst()) : trimmed
        // 默认白色，非法输入时回退
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        var value: UInt64 = 0
        let isValid = !hex.isEmpty && hex.allSatisfy { $0.isASCII && $0.isHexDigit }
        if isValid, Scanner(string: hex).scanHexInt64(&value) {
            switch hex.count {
            case 3: // RGB，每位重复扩展：f -> ff
                r = CGFloat((value >> 8) & 0xF) / 15.0
                g = CGFloat((value >> 4) & 0xF) / 15.0
                b = CGFloat(value & 0xF) / 15.0
            case 6: // RRGGBB
                r = CGFloat((value >> 16) & 0xFF) / 255.0
                g = CGFloat((value >> 8) & 0xFF) / 255.0
                b = CGFloat(value & 0xFF) / 255.0
            case 8: // RRGGBBAA，末两位为透明度
                r = CGFloat((value >> 24) & 0xFF) / 255.0
                g = CGFloat((value >> 16) & 0xFF) / 255.0
                b = CGFloat((value >> 8) & 0xFF) / 255.0
                a = CGFloat(value & 0xFF) / 255.0
            default:
                break
            }
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}
