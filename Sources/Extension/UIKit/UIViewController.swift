//
//  UIViewController.swift
//  HMCoreKit
//
//  UIViewController 扩展：子控制器管理、转场与 Popover 弹窗
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIViewController {
    // MARK: - 子视图与子控制器

    /// 在根视图上添加子视图
    func hm_addSubview(_ aview: UIView) {
        view.addSubview(aview)
    }

    /// 在根视图上按数组顺序添加多个子视图
    func hm_addSubViews(_ aviews: [UIView]) {
        view.hm_addSubviews(aviews)
    }

    /// 在根视图上按参数顺序添加多个子视图（可变参数版本）
    func hm_addSubViews(_ aviews: UIView...) {
        view.hm_addSubviews(aviews)
    }

    /// 添加子控制器，并把其子视图放入指定容器视图
    ///
    /// 已按 `addChild` → `addSubview` → `didMove(toParent:)` 的标准顺序调用
    ///
    /// - Parameters:
    ///   - child: 子控制器
    ///   - containerView: 承载子控制器视图的容器
    func hm_addChildViewController(_ child: UIViewController, toContainerView containerView: UIView) {
        addChild(child)
        containerView.addSubview(child.view)
        child.didMove(toParent: self)
    }

    /// 将当前控制器从父控制器中移除（连同其视图）
    ///
    /// - Note: 没有父控制器时不做任何处理
    func hm_removeViewAndControllerFromParentViewController() {
        guard parent != nil else { return }
        willMove(toParent: nil)
        removeFromParent()
        view.removeFromSuperview()
    }
}

public extension UIViewController {
    // MARK: - 模态转场

    /// 模态推出控制器
    ///
    /// - Parameters:
    ///   - vc: 目标控制器
    ///   - style: 模态样式，默认 `.fullScreen`
    ///   - completion: 完成回调
    func hm_presentVC(_ vc: UIViewController, style: UIModalPresentationStyle = .fullScreen, completion: (() -> Swift.Void)? = nil) {
        vc.modalPresentationStyle = style
        present(vc, animated: true, completion: completion)
    }

    /// 关闭当前模态控制器
    ///
    /// - Parameters:
    ///   - animated: 是否动画，默认 `true`
    ///   - completion: 完成回调
    func hm_dismissVC(animated: Bool = true, completion: (() -> Swift.Void)? = nil) {
        dismiss(animated: animated, completion: completion)
    }

    // MARK: - 导航转场

    /// Push 到指定控制器
    ///
    /// - Note: 当前控制器本身是 `UINavigationController` 时直接 push；否则使用其 `navigationController`，不在导航栈中时不做任何处理
    /// - Parameters:
    ///   - vc: 目标控制器
    ///   - animated: 是否动画，默认 `true`
    func hm_pushVC(_ vc: UIViewController, animated: Bool = true) {
        if let pvc = self as? UINavigationController {
            pvc.pushViewController(vc, animated: animated)
        } else {
            navigationController?.pushViewController(vc, animated: animated)
        }
    }

    /// Pop 返回
    ///
    /// - Parameter viewController: 目标控制器；传 `nil` 时返回上一级，否则 `popToViewController` 到指定控制器
    func hm_popVC(to viewController: UIViewController? = nil) {
        guard let tovc = viewController else {
            navigationController?.popViewController(animated: true)
            return
        }
        navigationController?.popToViewController(tovc, animated: true)
    }

    /// Pop 到导航栈根控制器
    func hm_popRootVC() {
        navigationController?.popToRootViewController(animated: true)
    }

    // MARK: - 控制器查找

    /// 沿响应链向上查找指定类型的控制器（包含自身）
    ///
    /// - Parameter controller: 目标控制器类型
    /// - Returns: 最近的该类型控制器；不存在时返回 `nil`
    func hm_findController<T: UIViewController>(controller: T.Type) -> T? {
        if let vc = self as? T {
            return vc
        }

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

    // MARK: - Popover 弹窗

    /// 以 Popover 形式弹出控制器
    ///
    /// - Note: 未传 `delegate` 时使用内置 fallback delegate（通过关联对象保活），保证 iPhone 上也以 popover 而非全屏形式弹出
    /// - Parameters:
    ///   - popoverContent: 弹出的控制器
    ///   - sourcePoint: 箭头指向的位置（基于当前控制器根视图坐标系）
    ///   - size: 内容尺寸，默认 `nil` 表示使用控制器自身 `preferredContentSize`
    ///   - delegate: popover 代理，默认 `nil`
    ///   - animated: 是否动画，默认 `true`
    ///   - completion: 完成回调
    func hm_presentPopover(_ popoverContent: UIViewController,
                           sourcePoint: CGPoint,
                           size: CGSize? = nil,
                           delegate: UIPopoverPresentationControllerDelegate? = nil,
                           animated: Bool = true,
                           completion: (() -> Void)? = nil) {
        popoverContent.modalPresentationStyle = .popover

        if let size = size {
            popoverContent.preferredContentSize = size
        }

        if let popoverPresentationVC = popoverContent.popoverPresentationController {
            popoverPresentationVC.sourceView = view
            popoverPresentationVC.sourceRect = CGRect(origin: sourcePoint, size: .zero)
            if let delegate = delegate {
                popoverPresentationVC.delegate = delegate
            } else {
                // 未传 delegate 时使用内置实现，保证 iPhone 上也以 popover 形式弹出；
                // delegate 是 weak，通过关联对象保活
                let fallback = HMPopoverFallbackDelegate()
                objc_setAssociatedObject(popoverContent, &hmPopoverFallbackDelegateKey, fallback, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                popoverPresentationVC.delegate = fallback
            }
        }

        present(popoverContent, animated: animated, completion: completion)
    }
}

// 不再给 UIViewController 全局添加 UIPopoverPresentationControllerDelegate 协议：
// 那会改变整个 App（含第三方 SDK）所有 modal 的自适应行为
private var hmPopoverFallbackDelegateKey: UInt8 = 0

/// 内置 popover 代理：始终返回 `.popover`，避免 iPhone 上退化为全屏
private final class HMPopoverFallbackDelegate: NSObject, UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController,
                                   traitCollection: UITraitCollection) -> UIModalPresentationStyle {
        return .popover
    }
}
