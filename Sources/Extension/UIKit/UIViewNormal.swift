//
//  UIViewNormal.swift
//  HMCoreKit
//
//  UIView 扩展：便利初始化、Nib 加载、控制器查找与截图
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIView {
    // MARK: - 便利初始化

    /// 创建带边距的视图，frame 基于父视图 bounds 四边内缩 `padding`
    ///
    /// - Note: 只计算 frame，不会自动 `addSubview`
    /// - Parameters:
    ///   - superView: 父视图（仅用于读取 bounds）
    ///   - padding: 四边内边距
    convenience init(superView: UIView, padding: CGFloat) {
        self.init(frame: CGRect(x: padding,
                                y: padding,
                                width: superView.bounds.width - padding * 2,
                                height: superView.bounds.height - padding * 2))
    }

    /// 创建与父视图大小相同的视图（原点为 .zero）
    ///
    /// - Note: 只计算 frame，不会自动 `addSubview`
    /// - Parameter superView: 父视图（仅用于读取尺寸）
    convenience init(superView: UIView) {
        self.init(frame: CGRect(origin: CGPoint.zero, size: superView.hm_size))
    }

    /// 创建以屏幕尺寸为 frame、指定背景色的视图
    ///
    /// - Parameter color: 背景色
    convenience init(color: UIColor) {
        self.init(frame: .init(x: 0, y: 0, width: HM.width, height: HM.height))
        backgroundColor = color
    }
}

public extension UIView {
    // MARK: - Nib 加载

    /// 从与类同名的 Nib 加载视图
    ///
    /// - Returns: Nib 中第一个匹配当前类型的视图；Nib 不存在或没有对应类型时返回 `nil`
    class func hm_loadNib() -> Self? {
        return hm_loadNib(self)
    }

    private class func hm_loadNib<T: UIView>(_ viewType: T.Type) -> T? {
        let className = viewType.hm_className
        let bundle = Bundle(for: viewType)
        // nib 缺失时 loadNibNamed 会抛异常，先检查资源是否存在
        guard bundle.path(forResource: className, ofType: "nib") != nil,
              let objects = bundle.loadNibNamed(className, owner: nil, options: nil) else {
            return nil
        }
        return objects.first(where: { $0 is T }) as? T
    }
}

public extension UIView {
    // MARK: - 控制器查找

    /// 沿响应链向上查找视图所属的视图控制器
    ///
    /// - Returns: 最近的控制器；未挂在控制器视图层级中时返回 `nil`
    func hm_viewController() -> UIViewController? {
        var viewController: UIViewController?
        var next = self.next
        while next != nil {
            if let vc = next as? UIViewController {
                viewController = vc
                break
            }
            next = next?.next
        }
        return viewController
    }

    /// 沿响应链向上查找指定类型的视图控制器
    ///
    /// - Parameter controller: 目标控制器类型
    /// - Returns: 最近的该类型控制器；不存在时返回 `nil`
    func hm_findController<T: UIViewController>(controller: T.Type) -> T? {
        var viewController: T?
        var next = self.next
        while next != nil {
            if let vc = next as? T {
                viewController = vc
                break
            }
            next = next?.next
        }
        return viewController
    }

    // MARK: - 截图与层级

    /// 将视图内容渲染为图片
    ///
    /// - Returns: 截图；bounds 宽或高为 0、渲染失败时返回空 `UIImage`
    func hm_toImage() -> UIImage {
        guard bounds.width > 0, bounds.height > 0 else { return UIImage() }
        UIGraphicsBeginImageContextWithOptions(bounds.size, isOpaque, 0.0)
        defer {
            UIGraphicsEndImageContext()
        }
        drawHierarchy(in: bounds, afterScreenUpdates: false)
        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }

    /// 沿 `superview` 向上获取最顶层的视图；没有父视图时返回自身
    func hm_rootView() -> UIView {
        guard let parentView = superview else {
            return self
        }
        return parentView.hm_rootView()
    }

    // MARK: - Auto Layout

    /// 同时设置指定轴向的抗拉伸（Content Hugging）与抗压缩（Compression Resistance）优先级
    ///
    /// - Parameters:
    ///   - priority: 优先级数值（0～1000）
    ///   - axis: 水平或垂直方向
    func hm_setHugAndCompress(priority: Float, axis: NSLayoutConstraint.Axis) {
        setContentHuggingPriority(.init(priority), for: axis)
        setContentCompressionResistancePriority(.init(priority), for: axis)
    }
}
