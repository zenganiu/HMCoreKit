//
//  CGFloat.swift
//  HMCoreKit
//
//  CGFloat 扩展：角度弧度换算、取整、符号判断与数值转换
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension CGFloat {
    // MARK: - 角度与弧度

    /// 角度转弧度
    var hm_degreesToRadians: CGFloat {
        return .pi * self / 180.0
    }

    /// 弧度转角度
    var hm_radiansToDegrees: CGFloat {
        return self * 180 / CGFloat.pi
    }

    // MARK: - 取整与符号

    /// 绝对值
    var hm_abs: CGFloat {
        return Swift.abs(self)
    }

    /// 向上取整：返回大于或等于原数且与之最接近的整数
    var hm_ceil: CGFloat {
        return Foundation.ceil(self)
    }

    /// 向下取整：返回小于或等于原数且与之最接近的整数
    var hm_floor: CGFloat {
        return Foundation.floor(self)
    }

    /// 是否为正数（大于 0）
    var hm_isPositive: Bool {
        return self > 0
    }

    /// 是否为负数（小于 0）
    var hm_isNegative: Bool {
        return self < 0
    }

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

    /// 转换为 Float
    var hm_float: Float {
        return Float(self)
    }

    /// 转换为 Double
    var hm_double: Double {
        return Double(self)
    }
}

public extension CGFloat {
    // MARK: - 随机数

    /// 生成 `[0, 1)` 区间的随机数
    static func hm_random() -> CGFloat {
        return CGFloat(Float(arc4random()) / Float(UInt32.max))
    }
}
