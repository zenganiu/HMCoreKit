//
//  UIAlertController.swift
//  HMCoreKit
//
//  UIAlertController 扩展：闭包式 Action 与快捷弹窗
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIAlertController {
    // MARK: - 添加 Action

    /// 添加默认样式的 Action
    ///
    /// - Parameters:
    ///   - title: 按钮标题
    ///   - complection: 点击回调
    func hm_addAction(title: String, complection: @escaping () -> Void) {
        let action = UIAlertAction(title: title, style: .default) { _ in
            complection()
        }
        addAction(action)
    }

    /// 添加警示（destructive，红色）样式的 Action
    ///
    /// - Parameters:
    ///   - title: 按钮标题
    ///   - complection: 点击回调
    func hm_addDestructiveAction(title: String, complection: @escaping () -> Void) {
        let action = UIAlertAction(title: title, style: .destructive) { _ in
            complection()
        }
        addAction(action)
    }

    /// 添加取消样式的 Action
    ///
    /// - Parameters:
    ///   - title: 按钮标题
    ///   - complection: 点击回调，默认空实现
    func hm_addCancelAction(title: String, complection: @escaping () -> Void = {}) {
        let action = UIAlertAction(title: title, style: .cancel) { _ in
            complection()
        }
        addAction(action)
    }

    /// 添加一个无配置的输入框（需要读取文本时使用系统 `addTextField(configurationHandler:)`）
    func hm_addTextFiled() {
        addTextField { _ in
        }
    }

    // MARK: - 快捷弹窗

    /// 创建并展示 Alert 样式弹窗
    ///
    /// - Parameters:
    ///   - title: 标题
    ///   - message: 副标题，默认 `nil`
    ///   - buttonTitle: 主按钮标题
    ///   - cancelButtonTitle: 取消按钮标题，默认 `nil` 表示不显示取消按钮
    ///   - viewController: 展示所在的控制器，默认当前顶层控制器
    ///   - complection: 主按钮点击回调，默认空实现
    static func hm_alert(title: String?,
                         message: String? = nil,
                         buttonTitle: String,
                         cancelButtonTitle: String? = nil,
                         on viewController: UIViewController? = HM.topVC(),
                         complection: @escaping () -> Void = {}) {
        let ac = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        if let cancelTitle = cancelButtonTitle {
            ac.addAction(UIAlertAction(
                title: cancelTitle,
                style: UIAlertAction.Style.cancel,
                handler: nil)
            )
        }
        ac.addAction(UIAlertAction(
            title: buttonTitle,
            style: UIAlertAction.Style.default,
            handler: { _ in
                complection()
        }))

        ac.hm_show(on: viewController)
    }

    /// 在指定控制器上展示弹窗
    ///
    /// - Parameter viewController: 展示所在的控制器，默认当前顶层控制器；为 `nil` 时不做任何处理
    func hm_show(on viewController: UIViewController? = HM.topVC()) {
        guard let vc = viewController else {
            return
        }
        vc.hm_presentVC(self)
    }
}
