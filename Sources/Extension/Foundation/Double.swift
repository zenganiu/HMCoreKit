//
//  Ex_Double.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//


#if canImport(CoreGraphics)
import CoreGraphics
#endif

// MARK: - 属性
public extension Double {
    /// 转换为整型数
    var hm_int: Int {
        return Int(self)
    }
    /// 转换为单精度浮点数
    var hm_float: Float {
        return Float(self)
    }
    /// 转换为无符号的整型数
    var hm_uint64: UInt64{
        return UInt64(self)
    }
    #if canImport(CoreGraphics)
    /// 转换为CGFloat
    var hm_cgFloat: CGFloat {
        return CGFloat(self)
    }
    #endif
}
