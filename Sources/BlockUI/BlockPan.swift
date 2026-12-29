//
//  BlockPan.swift
//  HMCoreKit
//
//  支持闭包回调的拖动手势
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// 以闭包回调的拖动手势（手势状态每次变化都会回调）
open class BlockPan: UIPanGestureRecognizer {
    /// 拖拽手势闭包
    private var panAction: ((UIPanGestureRecognizer) -> Void)?

    override public init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
    }

    /// 以闭包创建拖动手势
    ///
    /// - Parameter action: 拖动事件闭包，参数为手势对象（可通过 `state`、`translation(in:)` 读取进度）
    public convenience init(action: ((UIPanGestureRecognizer) -> Void)?) {
        self.init()
        panAction = action
        addTarget(self, action: #selector(BlockPan.didPan(_:)))
    }

    /// 手势状态变化回调，执行拖动闭包
    @objc open func didPan(_ pan: UIPanGestureRecognizer) {
        panAction? (pan)
    }
}
