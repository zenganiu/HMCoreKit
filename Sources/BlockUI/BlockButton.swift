//
//  BlockButton.swift
//  HMCoreKit
//
//  支持闭包点击事件与按下高亮蒙层的 UIButton
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// BlockButton 点击事件闭包，参数为按钮自身
public typealias BlockButtonAction = (_ sender: BlockButton) -> Void

/// 以闭包处理点击事件、按下时显示高亮蒙层的按钮
///
/// - Note:
///   - 点击事件对应 `.touchUpInside`；
///   - 只有设置了 `action` 才会有高亮蒙层效果；
///   - 闭包内引用按钮/控制器时请使用 `[weak self]` 避免循环引用。
open class BlockButton: UIButton {
    /// 按下时叠加的高亮蒙层（半透明黑色，按按钮形状遮罩），抬起时自动移除
    open var highlightLayer: CALayer?

    /// 点击事件闭包
    open var action: BlockButtonAction?

    // MARK: - 初始化

    /// 创建零 frame 的按钮
    public init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        defaultInit()
    }

    /// 以各 frame 分量创建按钮
    public init(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat) {
        super.init(frame: CGRect(x: x, y: y, width: w, height: h))
        defaultInit()
    }

    /// 以各 frame 分量和点击闭包创建按钮
    public init(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, action: BlockButtonAction?) {
        super.init(frame: CGRect(x: x, y: y, width: w, height: h))
        self.action = action
        defaultInit()
    }

    /// 以点击闭包创建零 frame 的按钮
    public init(action: @escaping BlockButtonAction) {
        super.init(frame: CGRect.zero)
        self.action = action
        defaultInit()
    }

    override public init(frame: CGRect) {
        super.init(frame: frame)
        defaultInit()
    }

    /// 以 frame 和点击闭包创建按钮
    public init(frame: CGRect, action: @escaping BlockButtonAction) {
        super.init(frame: frame)
        self.action = action
        defaultInit()
    }

    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        defaultInit()
    }

    /// 注册点击与高亮事件，并设置默认标题颜色（普通黑色、选中蓝色）
    private func defaultInit() {
        addTarget(self, action: #selector(BlockButton.didPressed(_:)), for: UIControl.Event.touchUpInside)
        addTarget(self, action: #selector(BlockButton.highlight), for: [UIControl.Event.touchDown, UIControl.Event.touchDragEnter])
        addTarget(self, action: #selector(BlockButton.unhighlight), for: [
            .touchUpInside,
            .touchUpOutside,
            .touchCancel,
            .touchDragExit,
        ])
        setTitleColor(.black, for: .normal)
        setTitleColor(.blue, for: .selected)
    }

    // MARK: - 点击事件

    /// 设置/替换点击事件闭包（重复调用只保留最新闭包）
    open func addAction(_ action: @escaping BlockButtonAction) {
        self.action = action
    }

    /// `.touchUpInside` 触发时调用，执行 `action` 闭包
    @objc open func didPressed(_ sender: BlockButton) {
        action?(sender)
    }

    // MARK: - 高亮蒙层

    /// 按下/拖入时添加高亮蒙层；未设置 `action` 时不生效
    @objc open func highlight() {
        if action == nil {
            return
        }
        let highlightLayer = CALayer()
        highlightLayer.frame = layer.bounds
        highlightLayer.backgroundColor = UIColor.black.cgColor
        highlightLayer.opacity = 0.5
        var maskImage: UIImage?
        UIGraphicsBeginImageContextWithOptions(layer.bounds.size, false, 0)
        if let context = UIGraphicsGetCurrentContext() {
            layer.render(in: context)
            maskImage = UIGraphicsGetImageFromCurrentImageContext()
        }
        UIGraphicsEndImageContext()
        let maskLayer = CALayer()
        maskLayer.contents = maskImage?.cgImage
        maskLayer.frame = highlightLayer.frame
        highlightLayer.mask = maskLayer
        layer.addSublayer(highlightLayer)
        self.highlightLayer = highlightLayer
    }

    /// 抬起/拖出/取消时移除高亮蒙层；未设置 `action` 时不生效
    @objc open func unhighlight() {
        if action == nil {
            return
        }
        highlightLayer?.removeFromSuperlayer()
        highlightLayer = nil
    }
}
