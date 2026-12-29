//
//  Operator.swift
//  HMCoreKit
//
//  Created by huimin on 2020/4/5.
//  Copyright © 2020 huimin. All rights reserved.
//

import Foundation

// MARK: - NSAttributedString 拼接
// 注：此前定义的全局 == <T: Equatable>(T?, T?) 与 [T]? 重载已移除，
// 它们与 Swift 标准库 Optional 的 == 重复且互相竞争，会接管整个工程的可选值比较。
// 标准库本身已支持可选值与可选数组的 == 比较（nil == nil 为 true）。

public func + (left: NSAttributedString, right: NSAttributedString) -> NSAttributedString {
    let ns = NSMutableAttributedString(attributedString: left)
    ns.append(right)
    return ns
}

public func += (left: inout NSAttributedString, right: NSAttributedString) {
    let ns = NSMutableAttributedString(attributedString: left)
    ns.append(right)
    left = ns
}
