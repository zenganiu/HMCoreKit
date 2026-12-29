//
//  Ex_UIStoryboard.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIStoryboard {
    /// 获取storyboard中控制器
    ///
    /// storyboard 资源不存在或控制器类型与 T 不匹配时返回 nil，不再强转崩溃。
    /// - Note: storyboard 存在但 identifier 不存在时，UIKit 自身仍会抛出异常，请确保 identifier 正确。
    /// - Parameter name: storyboard名称
    /// - Parameter vc: 控制器类型
    /// - Parameter identifier: 标识符；nil为类名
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
