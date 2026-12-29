//
//  UIWindow.swift
//  HMCoreKit
//
//  UIWindow 扩展：根控制器切换
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIWindow {
    /// 以转场动画切换根视图控制器
    ///
    /// - Parameters:
    ///   - rootVC: 新的根视图控制器
    ///   - options: 转场动画类型，默认交叉淡入淡出
    ///   - completion: 结束回调；动画被打断时也会回调，避免调用方一直等待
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
