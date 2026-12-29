//
//  Bool.swift
//  HMCoreKit
//
//  Bool 扩展：数字与字符串转换
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

public extension Bool {
    // MARK: - 转换为数字

    /// 转换为 Int：`false` 为 0，`true` 为 1
    var hm_int: Int {
        return self ? 1 : 0
    }

    // MARK: - 转换为字符串

    /// 转换为字符串：`false` 为 `"false"`，`true` 为 `"true"`
    var hm_string: String {
        return self ? "true" : "false"
    }
}
