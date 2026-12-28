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
    ///Int
    var hm_int: Int {
        return Int(self)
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
