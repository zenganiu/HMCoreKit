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
    var hm_uInt: UInt {
        return UInt(self)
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
        var number = Swift.abs(self)
        while number != 0 {
            let xNumber = number % 10
            digits.append(xNumber)
            number /= 10
        }
        digits.reverse()
        return digits
    }

    // MARK: - 位数

    /// 位数
    var hm_digitsCount: Int {
        guard self != 0 else { return 1 }
        let number = Swift.abs(self).hm_double
        return Int(log10(number) + 1)
    }
}
