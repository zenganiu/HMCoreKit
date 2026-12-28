//
//  Ex_Bool.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/27.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation


public extension Bool {
    // MARK: - 转换成数字

    /// 转换成数字:  false.hm_int -> 0；true.hm_int -> 1
    var hm_int: Int {
        return self ? 1 : 0
    }

    // MARK: - 转换成数字

    /// 转换成字符串: false.hm_string -> "false"；true.hm_string -> "true"
    var hm_string: String {
        return self ? "true" : "false"
    }
}
