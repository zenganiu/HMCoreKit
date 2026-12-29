//
//  Float.swift
//  HMCoreKit
//
//  Float 扩展：数值类型转换
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//

#if canImport(CoreGraphics)
import CoreGraphics
#endif

public extension Float {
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
        Double(self).hm_intOrNil
    }

    /// 转换为 Double
    var hm_double: Double {
        return Double(self)
    }

    #if canImport(CoreGraphics)
    /// 转换为 CGFloat
    var hm_cgFloat: CGFloat {
        return CGFloat(self)
    }
    #endif
}
