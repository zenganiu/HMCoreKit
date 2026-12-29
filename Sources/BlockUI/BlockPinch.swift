//
//  BlockPinch.swift
//  HMCoreKit
//
//  支持闭包回调的捏合（缩放）手势
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// 以闭包回调的捏合（缩放）手势（手势状态每次变化都会回调）
open class BlockPinch: UIPinchGestureRecognizer {
    /// 缩放手势事件
    private var pinchAction: ((UIPinchGestureRecognizer) -> Void)?

    override public init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
    }

    /// 以闭包创建捏合手势
    ///
    /// - Parameter action: 捏合事件闭包，参数为手势对象（可通过 `scale`、`velocity` 读取缩放信息）
    public convenience init(action: ((UIPinchGestureRecognizer) -> Void)?) {
        self.init()
        pinchAction = action
        addTarget(self, action: #selector(BlockPinch.didPinch(_:)))
    }

    /// 手势状态变化回调，执行捏合闭包
    @objc open func didPinch(_ pinch: UIPinchGestureRecognizer) {
        pinchAction? (pinch)
    }
}
