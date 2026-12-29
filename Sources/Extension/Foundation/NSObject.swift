//
//  NSObject.swift
//  HMCoreKit
//
//  NSObject 扩展：类名获取与通知移除
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

public extension NSObject {
    /// 类名（不含模块名前缀），例如 `"HMObserverProbe"`
    ///
    /// - Note: `private` 类型的运行时名可能包含哈希，建议需要稳定类名的类型使用 `internal` 及以上访问级别
    static var hm_className: String {
        guard let name = NSStringFromClass(self).components(separatedBy: ".").last else {
            return ""
        }
        return name
    }

    /// 从默认通知中心移除当前对象的所有观察者注册
    func hm_removeNotificationsObserver() {
        NotificationCenter.default.removeObserver(self)
    }
}
