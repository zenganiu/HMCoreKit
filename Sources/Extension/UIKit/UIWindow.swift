//
//  Ex_UIWindow.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIWindow {
    /// 切换根视图控制器
    /// - Parameters:
    ///   - rootVC: 控制器
    ///   - options: 动画类型
    ///   - completion: 结束后回调（动画被打断时也会回调，避免调用方一直等待）
    func hm_switchRootVC(rootVC: UIViewController,
                         options: UIView.AnimationOptions = .transitionCrossDissolve,
                         completion: (() -> Void)? = nil) {
        // 不再设置 rootVC.modalTransitionStyle，那是与本方法无关的副作用
        UIView.transition(with: self, duration: 0.5, options: options, animations: {
            let oldState = UIView.areAnimationsEnabled
            UIView.setAnimationsEnabled(false)
            self.rootViewController = rootVC
            UIView.setAnimationsEnabled(oldState)

        }, completion: { _ in
            completion?()
        })
    }
}
