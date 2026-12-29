//
//  Int.swift
//  HMCoreKit
//
//  Int 扩展：角度弧度换算、数值转换与数位拆分
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

public extension Int {
    // MARK: - 角度与弧度

    /// 角度转弧度，例如 `180.hm_degreesToRadians == .pi`
    var hm_degreesToRadians: Double {
        return Double.pi * Double(self) / 180.0
    }

    /// 弧度转角度，例如 `Int(...)` 形式的弧度值转为角度数值
    var hm_radiansToDegrees: Double {
        return Double(self) * 180 / Double.pi
    }

    // MARK: - 数值转换

    /// 转换为 UInt
    ///
    /// - Important: 负数会触发运行时错误，输入不确定时请使用 ``hm_uIntOrNil``
    var hm_uInt: UInt {
        return UInt(self)
    }

    /// 安全转换为 UInt
    ///
    /// - Returns: 转换结果；负数时返回 `nil`
    var hm_uIntOrNil: UInt? {
        return UInt(exactly: self)
    }

    /// 转换为 Double
    var hm_double: Double {
        return Double(self)
    }

    /// 转换为 Float
    var hm_float: Float {
        return Float(self)
    }

    #if canImport(CoreGraphics)
        /// 转换为 CGFloat
        var hm_cgFloat: CGFloat {
            return CGFloat(self)
        }
    #endif

    // MARK: - 数位

    /// 各位数字组成的数组（高位在前，不含负号）
    ///
    /// ```swift
    /// 123.hm_digits   // [1, 2, 3]
    /// (-123).hm_digits // [1, 2, 3]
    /// 0.hm_digits     // [0]
    /// ```
    ///
    /// - Note: 内部使用 `magnitude` 取绝对值，`Int.min` 也安全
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

    /// 位数（不含负号；`Int.min` 也安全）
    var hm_digitsCount: Int {
        return hm_digits.count
    }
}
