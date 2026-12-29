//
//  Ex_Float.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//

#if canImport(CoreGraphics)
import CoreGraphics
#endif

// MARK: - 属性
public extension Float {
    /// 转换为 Int（截断小数）
    /// - Note: NaN、Infinity 或超出 Int 表示范围时会触发运行时错误，不确定输入请使用 hm_intOrNil
    var hm_int: Int {
        return Int(self)
    }

    /// 安全转换为 Int（截断小数）；NaN、Infinity 或超出表示范围时返回 nil
    var hm_intOrNil: Int? {
        Double(self).hm_intOrNil
    }
    /// Double.
    var hm_double: Double {
        return Double(self)
    }
    #if canImport(CoreGraphics)
    /// CGFloat.
    var hm_cgFloat: CGFloat {
        return CGFloat(self)
    }
    #endif
}
