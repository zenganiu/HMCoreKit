//
//  Ex_Int.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

public extension Int {
    // MARK: - 角度转换成弧度

    /// 角度转换成弧度
    var hm_degreesToRadians: Double {
        return Double.pi * Double(self) / 180.0
    }

    // MARK: - 弧度转换成角度

    /// 弧度转换成角度
    var hm_radiansToDegrees: Double {
        return Double(self) * 180 / Double.pi
    }

    // MARK: - 转换成无符号整型

    /// UInt
    /// - Note: 负数会触发运行时错误，不确定输入请使用 hm_uIntOrNil
    var hm_uInt: UInt {
        return UInt(self)
    }

    /// 安全转换为 UInt，负数或无法表示时返回 nil
    var hm_uIntOrNil: UInt? {
        return UInt(exactly: self)
    }

    /// Double
    var hm_double: Double {
        return Double(self)
    }

    /// Float
    var hm_float: Float {
        return Float(self)
    }

    #if canImport(CoreGraphics)
        /// CGFloat
        var hm_cgFloat: CGFloat {
            return CGFloat(self)
        }
    #endif

    // MARK: - 数字数组 (高位在前)

    /// 数字数组 (高位在前)
    var hm_digits: [Int] {
        guard self != 0 else { return [0] }
        var digits = [Int]()
        // 用 magnitude 而不是 abs：Swift.abs(Int.min) 会溢出崩溃
        var number = self.magnitude
        while number != 0 {
            digits.append(Int(number % 10))
            number /= 10
        }
        digits.reverse()
        return digits
    }

    // MARK: - 位数

    /// 位数（不含负号；Int.min 也安全）
    var hm_digitsCount: Int {
        return hm_digits.count
    }
}
