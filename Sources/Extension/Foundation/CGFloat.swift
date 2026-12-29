//
//  Ex_CGFloat.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit


// MARK: - 属性

public extension CGFloat {
    // MARK: - 角度转换成弧度

    /// 角度转换成弧度
    var hm_degreesToRadians: CGFloat {
        return .pi * self / 180.0
    }

    // MARK: - 弧度转换成角度

    /// 弧度转换成角度
    var hm_radiansToDegrees: CGFloat {
        return self * 180 / CGFloat.pi
    }

    // MARK: - 绝对值

    /// 绝对值
    var hm_abs: CGFloat {
        return Swift.abs(self)
    }

    // MARK: - 向上取整，返回的是大于或等于原数,并且与之最接近的整数

    /// 向上取整，返回的是大于或等于原数,并且与之最接近的整数
    var hm_ceil: CGFloat {
        return Foundation.ceil(self)
    }

    // MARK: - 向下取整，它返回的是小于或等于原数,并且与之最接近的整

    /// 向下取整，它返回的是小于或等于原数,并且与之最接近的整数
    var hm_floor: CGFloat {
        return Foundation.floor(self)
    }

    // MARK: - 是否是正数

    /// 是否是正数
    var hm_isPositive: Bool {
        return self > 0
    }

    // MARK: - 是否是负数

    /// 是否是负数
    var hm_isNegative: Bool {
        return self < 0
    }

    // MARK: - 转换为整型

    /// 转换为整型（截断小数）
    /// - Note: NaN、Infinity 或超出 Int 表示范围时会触发运行时错误，不确定输入请使用 hm_intOrNil
    var hm_int: Int {
        return Int(self)
    }

    // MARK: - 转换为单精度浮点型

    /// 转换为单精度浮点型
    var hm_float: Float {
        return Float(self)
    }

    // MARK: - 转换为双精度浮点型

    /// 转换为双精度浮点型
    var hm_double: Double {
        return Double(self)
    }
}

//MARK: - 类方法
public extension CGFloat {
    // MARK: - 随机数

    /// 随机数，范围 [0, 1)
    static func hm_random() -> CGFloat {
        return CGFloat(Float(arc4random()) / Float(UInt32.max))
    }

    /// 转换为整型（截断小数）
    /// - Note: NaN、Infinity 或超出 Int 表示范围时会触发运行时错误，不确定输入请使用 hm_intOrNil
    var hm_intOrNil: Int? {
        Double(self).hm_intOrNil
    }
}
