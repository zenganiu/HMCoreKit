//
//  UIEdgeInsets.swift
//  HMCoreKit
//
//  UIEdgeInsets 扩展：四边相同内边距的便利初始化
//  Created by huimin on 2020/3/11.
//  Copyright © 2020 huimin. All rights reserved.
//

import UIKit

public extension UIEdgeInsets {
    /// 创建四边相同内边距的 `UIEdgeInsets`
    ///
    /// - Parameter all: 上、左、下、右四边共用的内边距值
    init(all: CGFloat) {
        self.init(top: all, left: all, bottom: all, right: all)
    }
}
