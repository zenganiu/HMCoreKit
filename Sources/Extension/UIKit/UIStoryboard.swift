//
//  UIStoryboard.swift
//  HMCoreKit
//
//  UIStoryboard 扩展：按类型安全实例化控制器
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIStoryboard {
    /// 从 storyboard 实例化指定类型的控制器
    ///
    /// - Parameters:
    ///   - name: storyboard 名称（不含扩展名）
    ///   - vc: 控制器类型，同时用于定位所在 bundle
    ///   - identifier: storyboard ID；传 `nil` 时使用控制器的类名
    /// - Returns: 控制器实例；storyboard 资源不存在或类型不匹配时返回 `nil`
    /// - Important: storyboard 存在但 identifier 不存在时，UIKit 自身仍会抛出异常，请确保 identifier 正确
    static func hm_initViewController<T: UIViewController>(name: String, vc: T.Type, identifier: String? = nil) -> T? {
        let ident = identifier ?? T.hm_className
        let bundle = Bundle(for: vc.self)
        // storyboard 编译产物为 .storyboardc，先检查资源是否存在，避免 UIKit 直接抛异常
        guard bundle.path(forResource: name, ofType: "storyboardc") != nil else { return nil }
        if #available(iOS 13.0, *) {
            let vc = UIStoryboard(name: name, bundle: bundle).instantiateViewController(identifier: ident)
            return vc as? T
        } else {
            let vc = UIStoryboard(name: name, bundle: bundle).instantiateViewController(withIdentifier: ident)
            return vc as? T
        }
    }
}
