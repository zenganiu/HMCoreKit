//
//  Double.swift
//  HMCoreKit
//
//  Double 扩展：数值类型转换
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//

#if canImport(CoreGraphics)
import CoreGraphics
#endif

public extension Double {
    // MARK: - 数值转换

    /// 转换为 Int（截断小数部分）
    ///
    /// - Important: NaN、Infinity 或超出 Int 表示范围时会触发运行时错误，输入不确定时请使用 ``hm_intOrNil``
    var hm_int: Int {
        return Int(self)
    }

    /// 安全转换为 Int（截断小数部分）
    ///
    /// - Returns: 转换结果；NaN、Infinity 或超出 Int 表示范围时返回 `nil`
    var hm_intOrNil: Int? {
        // Double(Int.max) 向上舍入为 2^63，因此上界用严格小于；
        // Double(Int.min) 精确等于 -2^63，Int() 转换合法
        guard self.isFinite, self >= Double(Int.min), self < Double(Int.max) else { return nil }
        return Int(self)
    }

    /// 转换为 Float（单精度浮点数）
    var hm_float: Float {
        return Float(self)
    }

    /// 转换为 UInt64（截断小数部分）
    ///
    /// - Important: 负数、NaN、Infinity 或超出 UInt64 表示范围时会触发运行时错误，输入不确定时请使用 ``hm_uint64OrNil``
    var hm_uint64: UInt64 {
        return UInt64(self)
    }

    /// 安全转换为 UInt64（截断小数部分）
    ///
    /// - Returns: 转换结果；负数、NaN、Infinity 或超出 UInt64 表示范围时返回 `nil`
    var hm_uint64OrNil: UInt64? {
        guard self.isFinite, self >= 0, self < Double(UInt64.max) else { return nil }
        return UInt64(self)
    }

    #if canImport(CoreGraphics)
    /// 转换为 CGFloat
    var hm_cgFloat: CGFloat {
        return CGFloat(self)
    }
    #endif
}
