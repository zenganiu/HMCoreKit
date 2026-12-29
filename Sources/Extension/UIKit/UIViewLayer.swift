//
//  UIViewLayer.swift
//  HMCoreKit
//
//  UIView 扩展：圆角、阴影、边框线与图形绘制
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIView {
    // MARK: - 圆角

    /// 设置圆角
    ///
    /// - Parameters:
    ///   - radius: 圆角半径
    ///   - masksToBounds: 是否裁剪超出圆角的内容，默认 `true`；需要叠加阴影时传 `false`，否则阴影会被裁掉
    func hm_cornerRadius(radius: CGFloat, masksToBounds: Bool = true) {
        layer.cornerRadius = radius
        layer.masksToBounds = masksToBounds
    }

    /// 设置指定角的圆角（`cornerRadius + maskedCorners` 实现）
    ///
    /// - Note: bounds 变化后圆角自动跟随；会开启 `masksToBounds`，与阴影不能同时使用
    /// - Parameters:
    ///   - corners: 需要圆角的位置（可组合多个角）
    ///   - radius: 圆角半径
    func hm_corners(_ corners: UIRectCorner, radius: CGFloat) {
        var maskedCorners: CACornerMask = []
        if corners.contains(.topLeft) { maskedCorners.insert(.layerMinXMinYCorner) }
        if corners.contains(.topRight) { maskedCorners.insert(.layerMaxXMinYCorner) }
        if corners.contains(.bottomLeft) { maskedCorners.insert(.layerMinXMaxYCorner) }
        if corners.contains(.bottomRight) { maskedCorners.insert(.layerMaxXMaxYCorner) }
        layer.mask = nil
        layer.cornerRadius = radius
        layer.maskedCorners = maskedCorners
        layer.masksToBounds = true
    }

    /// 将视图修饰为圆形/胶囊形（圆角半径取宽高较小值的一半）
    ///
    /// - Parameters:
    ///   - color: 边框颜色，默认 `nil` 表示透明
    ///   - width: 边框宽度，默认 `nil` 表示 0
    func hm_roundView(withBorderColor color: UIColor? = nil, withBorderWidth width: CGFloat? = nil) {
        hm_cornerRadius(radius: min(frame.size.height, frame.size.width) / 2)
        layer.borderWidth = width ?? 0
        layer.borderColor = color?.cgColor ?? UIColor.clear.cgColor
    }

    /// 清除无遮罩修饰相关的属性（圆角、mask、边框、maskedCorners）
    func hm_nakedView() {
        layer.mask = nil
        layer.borderWidth = 0
        layer.cornerRadius = 0
        layer.maskedCorners = []
    }

    // MARK: - 阴影

    /// 添加阴影
    ///
    /// - Note:
    ///   - 不写死 `shadowPath`（会随布局变化失效），由 Core Animation 按图层形状自动推导；
    ///   - 不会改动 `masksToBounds`，使用圆角裁剪请配合 ``hm_cornerRadius(radius:masksToBounds:)``；
    ///   - 需要更高渲染性能时，可在布局完成后调用 ``hm_updateShadowPath(cornerRadius:)``。
    /// - Parameters:
    ///   - offset: 阴影偏移量
    ///   - radius: 阴影模糊半径
    ///   - color: 阴影颜色
    ///   - opacity: 阴影透明度（0～1）
    ///   - cornerRadius: 仅为兼容旧调用保留，已不再使用（固定 shadowPath 无法随布局更新）
    func hm_shadow(offset: CGSize, radius: CGFloat, color: UIColor, opacity: Float, cornerRadius: CGFloat? = nil) {
        layer.shadowOffset = offset
        layer.shadowRadius = radius
        layer.shadowOpacity = opacity
        layer.shadowColor = color.cgColor
        layer.shadowPath = nil
    }

    /// 按当前 bounds 刷新阴影路径（布局完成后调用可提升阴影渲染性能）
    ///
    /// - Parameter cornerRadius: 圆角半径；传 `nil` 表示按矩形路径；bounds 为空时清空 `shadowPath`
    func hm_updateShadowPath(cornerRadius: CGFloat?) {
        guard bounds.width > 0, bounds.height > 0 else {
            layer.shadowPath = nil
            return
        }
        let path: UIBezierPath
        if let cornerRadius = cornerRadius, cornerRadius > 0 {
            path = UIBezierPath(roundedRect: bounds, cornerRadius: cornerRadius)
        } else {
            path = UIBezierPath(rect: bounds)
        }
        layer.shadowPath = path.cgPath
    }

    // MARK: - 边框

    /// 设置边框（不会改动 `masksToBounds`，避免意外裁剪阴影或子视图）
    ///
    /// - Parameters:
    ///   - width: 边框宽度
    ///   - color: 边框颜色
    func hm_border(width: CGFloat, color: UIColor) {
        layer.borderWidth = width
        layer.borderColor = color.cgColor
    }

    /// 在顶部添加一条指定粗细的分隔线（重复调用复用同一子层）
    ///
    /// - Parameters:
    ///   - size: 线宽（即线的高度）
    ///   - color: 线颜色
    func hm_borderTop(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: 0, y: 0, width: frame.width, height: size, color: color,
                         key: "hm_borderTop")
    }

    /// 在顶部添加一条带左右边距的分隔线（重复调用复用同一子层）
    ///
    /// - Parameters:
    ///   - size: 线宽（即线的高度）
    ///   - color: 线颜色
    ///   - padding: 左右边距
    func hm_borderTopWithPadding(size: CGFloat, color: UIColor, padding: CGFloat) {
        hm_borderUtility(x: padding, y: 0, width: frame.width - padding * 2, height: size, color: color,
                         key: "hm_borderTopWithPadding")
    }

    /// 在底部添加一条分隔线（重复调用复用同一子层）
    func hm_borderBottom(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: 0, y: frame.height - size, width: frame.width, height: size, color: color,
                         key: "hm_borderBottom")
    }

    /// 在左侧添加一条分隔线（重复调用复用同一子层）
    func hm_borderLeft(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: 0, y: 0, width: size, height: frame.height, color: color,
                         key: "hm_borderLeft")
    }

    /// 在右侧添加一条分隔线（重复调用复用同一子层）
    func hm_borderRight(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: frame.width - size, y: 0, width: size, height: frame.height, color: color,
                         key: "hm_borderRight")
    }

    /// 内部方法：同名子层已存在时复用并更新，避免重复调用不断叠加子层
    fileprivate func hm_borderUtility(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat, color: UIColor,
                                      key: String) {
        let border: CALayer
        if let existing = layer.sublayers?.first(where: { $0.name == key }) {
            border = existing
        } else {
            border = CALayer()
            border.name = key
            layer.addSublayer(border)
        }
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: x, y: y, width: width, height: height)
    }

    // MARK: - 图形绘制

    /// 在视图内绘制圆形（以宽度为直径，圆角路径实现），可填充并描边
    ///
    /// - Note: 重复调用复用同一 `CAShapeLayer`；frame 变化后需要重新调用以更新路径
    /// - Parameters:
    ///   - fillColor: 填充颜色
    ///   - strokeColor: 描边颜色
    ///   - strokeWidth: 描边宽度
    func hm_drawCircle(fillColor: UIColor, strokeColor: UIColor, strokeWidth: CGFloat) {
        let path = UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: hm_width, height: hm_height), cornerRadius: hm_width / 2)
        let shapeLayer = hm_reusableShapeLayer(named: "hm_drawCircle")
        shapeLayer.path = path.cgPath
        shapeLayer.fillColor = fillColor.cgColor
        shapeLayer.strokeColor = strokeColor.cgColor
        shapeLayer.lineWidth = strokeWidth
    }

    /// 在视图内绘制圆形描边（以宽度为直径，无填充）
    ///
    /// - Note: 重复调用复用同一 `CAShapeLayer`；frame 变化后需要重新调用以更新路径
    /// - Parameters:
    ///   - width: 描边宽度
    ///   - color: 描边颜色
    func hm_drawStroke(width: CGFloat, color: UIColor) {
        let path = UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: hm_width, height: hm_width), cornerRadius: hm_width / 2)
        let shapeLayer = hm_reusableShapeLayer(named: "hm_drawStroke")
        shapeLayer.path = path.cgPath
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = color.cgColor
        shapeLayer.lineWidth = width
    }

    /// 复用已有的同名 CAShapeLayer，没有则创建并加入
    fileprivate func hm_reusableShapeLayer(named name: String) -> CAShapeLayer {
        if let existing = layer.sublayers?.compactMap({ $0 as? CAShapeLayer }).first(where: { $0.name == name }) {
            return existing
        }
        let shapeLayer = CAShapeLayer()
        shapeLayer.name = name
        layer.addSublayer(shapeLayer)
        return shapeLayer
    }
}
