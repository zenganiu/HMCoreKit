//
//  UIViewTransform.swift
//  HMCoreKit
//
//  UIView 扩展：带透视的 3D 旋转与缩放
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIView {
    // MARK: - 3D 旋转

    /// 绕 X 轴旋转（带透视效果）
    ///
    /// - Note: 透视项 `m34` 为 -1/1000，旋转后 `m34` 会被 `CATransform3DRotate` 按 `cosθ` 联动缩放
    /// - Parameter x: 旋转角度（单位：度）
    func hm_rotationX(_ x: CGFloat) {
        var transform = CATransform3DIdentity
        transform.m34 = 1.0 / -1000.0
        transform = CATransform3DRotate(transform, x.hm_degreesToRadians, 1.0, 0.0, 0.0)
        layer.transform = transform
    }

    /// 绕 Y 轴旋转（带透视效果）
    ///
    /// - Note: 透视项 `m34` 为 -1/1000，旋转后 `m34` 会被 `CATransform3DRotate` 按 `cosθ` 联动缩放
    /// - Parameter y: 旋转角度（单位：度）
    func hm_rotationY(_ y: CGFloat) {
        var transform = CATransform3DIdentity
        transform.m34 = 1.0 / -1000.0
        transform = CATransform3DRotate(transform, y.hm_degreesToRadians, 0.0, 1.0, 0.0)
        layer.transform = transform
    }

    /// 绕 Z 轴旋转（带透视效果）
    ///
    /// - Note: Z 轴旋转不影响透视项 `m34`
    /// - Parameter z: 旋转角度（单位：度）
    func hm_rotationZ(_ z: CGFloat) {
        var transform = CATransform3DIdentity
        transform.m34 = 1.0 / -1000.0
        transform = CATransform3DRotate(transform, z.hm_degreesToRadians, 0.0, 0.0, 1.0)
        layer.transform = transform
    }

    /// 依次绕 X、Y、Z 轴旋转（带透视效果）
    ///
    /// - Parameters:
    ///   - x: X 轴旋转角度（单位：度）
    ///   - y: Y 轴旋转角度（单位：度）
    ///   - z: Z 轴旋转角度（单位：度）
    func hm_rotation(x: CGFloat, y: CGFloat, z: CGFloat) {
        var transform = CATransform3DIdentity
        transform.m34 = 1.0 / -1000.0
        transform = CATransform3DRotate(transform, x.hm_degreesToRadians, 1.0, 0.0, 0.0)
        transform = CATransform3DRotate(transform, y.hm_degreesToRadians, 0.0, 1.0, 0.0)
        transform = CATransform3DRotate(transform, z.hm_degreesToRadians, 0.0, 0.0, 1.0)
        layer.transform = transform
    }

    // MARK: - 缩放

    /// 按 X、Y 方向倍率缩放（Z 方向保持 1）
    ///
    /// - Parameters:
    ///   - x: X 方向缩放倍率
    ///   - y: Y 方向缩放倍率
    func hm_scale(x: CGFloat, y: CGFloat) {
        var transform = CATransform3DIdentity
        transform.m34 = 1.0 / -1000.0
        transform = CATransform3DScale(transform, x, y, 1)
        layer.transform = transform
    }
}
