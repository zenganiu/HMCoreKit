//
//  Ex_UIViewLayer.swift
//  HMCoreKit
//
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

// MARK: - 图层（圆角、阴影、边框）

public extension UIView {
    // MARK: - 设置圆角

    /// 设置圆角
    /// - Parameters:
    ///   - radius: 半径
    ///   - masksToBounds: 是否裁剪超出圆角的内容；需要叠加阴影时传 false，否则阴影会被裁掉
    func hm_cornerRadius(radius: CGFloat, masksToBounds: Bool = true) {
        layer.cornerRadius = radius
        layer.masksToBounds = masksToBounds
    }

    // MARK: - 添加阴影

    /// 添加阴影
    ///
    /// 不写死 shadowPath（会随布局变化失效），由 Core Animation 按图层形状自动推导；
    /// 需要高性能时可在布局完成后调用 hm_updateShadowPath(cornerRadius:)。
    /// 注意：不会改动 masksToBounds，使用圆角裁剪请配合 hm_cornerRadius(radius:masksToBounds:)
    /// - Parameters:
    ///   - offset: 偏移量
    ///   - radius: 阴影半径
    ///   - color: 颜色
    ///   - opacity: 透明度
    ///   - cornerRadius: 仅为兼容旧调用保留，已不再使用（固定 shadowPath 无法随布局更新）
    func hm_shadow(offset: CGSize, radius: CGFloat, color: UIColor, opacity: Float, cornerRadius: CGFloat? = nil) {
        layer.shadowOffset = offset
        layer.shadowRadius = radius
        layer.shadowOpacity = opacity
        layer.shadowColor = color.cgColor
        layer.shadowPath = nil
    }

    /// 按当前 bounds 刷新阴影路径（布局完成后调用可提升阴影渲染性能）
    /// - Parameter cornerRadius: 圆角半径；传 nil 表示无圆角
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

    // MARK: - 添加边框

    /// 添加边框（不会改动 masksToBounds，避免意外裁剪阴影或子视图）
    /// - Parameter width: 边框宽度
    /// - Parameter color: 边框颜色
    func hm_border(width: CGFloat, color: UIColor) {
        layer.borderWidth = width
        layer.borderColor = color.cgColor
    }

    // MARK: - 在边框顶部添加一条线

    /// 在边框顶部添加一条线
    /// - Parameter size: 线宽
    /// - Parameter color: 线颜色
    func hm_borderTop(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: 0, y: 0, width: frame.width, height: size, color: color,
                         key: "hm_borderTop")
    }

    // MARK: - 在边框顶部添加一条线

    /// 在边框顶部添加一条线
    /// - Parameter size: 线宽
    /// - Parameter color: 线颜色
    /// - Parameter padding: 边距
    func hm_borderTopWithPadding(size: CGFloat, color: UIColor, padding: CGFloat) {
        hm_borderUtility(x: padding, y: 0, width: frame.width - padding * 2, height: size, color: color,
                         key: "hm_borderTopWithPadding")
    }

    // MARK: - 在边框底部添加一条线

    /// 在边框底部添加一条线
    /// - Parameter size: 线宽
    /// - Parameter color: 线颜色
    func hm_borderBottom(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: 0, y: frame.height - size, width: frame.width, height: size, color: color,
                         key: "hm_borderBottom")
    }

    // MARK: - 在边框左边添加一条线

    /// 在边框左边添加一条线
    /// - Parameter size: 线宽
    /// - Parameter color: 线颜色
    func hm_borderLeft(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: 0, y: 0, width: size, height: frame.height, color: color,
                         key: "hm_borderLeft")
    }

    // MARK: - 在边框右边添加一条线

    /// 在边框右边添加一条线
    /// - Parameter size: 线宽
    /// - Parameter color: 线颜色
    func hm_borderRight(size: CGFloat, color: UIColor) {
        hm_borderUtility(x: frame.width - size, y: 0, width: size, height: frame.height, color: color,
                         key: "hm_borderRight")
    }

    // MARK: - 内部方法，画线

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

    // MARK: - 矩形框内画圆并填充颜色（起点(0,0),直径等于宽度

    /// 矩形框内画圆并填充颜色（起点(0,0),直径等于宽度）
    /// - Parameter fillColor: 填充颜色
    /// - Parameter strokeColor: 线颜色
    /// - Parameter strokeWidth: 线宽
    func hm_drawCircle(fillColor: UIColor, strokeColor: UIColor, strokeWidth: CGFloat) {
        let path = UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: hm_width, height: hm_height), cornerRadius: hm_width / 2)
        let shapeLayer = hm_reusableShapeLayer(named: "hm_drawCircle")
        shapeLayer.path = path.cgPath
        shapeLayer.fillColor = fillColor.cgColor
        shapeLayer.strokeColor = strokeColor.cgColor
        shapeLayer.lineWidth = strokeWidth
    }

    // MARK: - 矩形框内画圆（起点(0,0),直径等于宽度

    /// 矩形框内画圆（起点(0,0),直径等于宽度）
    /// - Parameter width: 线宽
    /// - Parameter color: 线颜色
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

    // MARK: - 设置圆角（指定角）

    /// 设置圆角
    ///
    /// 使用 layer.cornerRadius + maskedCorners 实现，bounds 变化后圆角自动跟随；
    /// 注意：会开启 masksToBounds，与阴影不能同时使用
    /// - Parameter corners: 圆角位置
    /// - Parameter radius: 半径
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

    // MARK: - 矩形内切的圆

    /// 矩形内切的圆
    /// - Parameter color: 颜色
    /// - Parameter width: 边框宽度
    func hm_roundView(withBorderColor color: UIColor? = nil, withBorderWidth width: CGFloat? = nil) {
        hm_cornerRadius(radius: min(frame.size.height, frame.size.width) / 2)
        layer.borderWidth = width ?? 0
        layer.borderColor = color?.cgColor ?? UIColor.clear.cgColor
    }

    // MARK: - 无遮罩修饰

    /// 无遮罩修饰（清除圆角、mask、边框）
    func hm_nakedView() {
        layer.mask = nil
        layer.borderWidth = 0
        layer.cornerRadius = 0
        layer.maskedCorners = []
    }
}
