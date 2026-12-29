//
//  BlockTap.swift
//  HMCoreKit
//
//  支持闭包回调的点击手势
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// 以闭包回调的点击手势
open class BlockTap: UITapGestureRecognizer {
    /// 点击手势事件
    private var tapAction: ((UITapGestureRecognizer) -> Void)?

    override public init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
    }

    /// 以闭包创建点击手势
    ///
    /// - Parameters:
    ///   - tapCount: 需要的点击次数，默认 1（双击传 2）
    ///   - fingerCount: 需要的手指数量，默认 1
    ///   - action: 点击事件闭包
    public convenience init(
        tapCount: Int = 1,
        fingerCount: Int = 1,
        action: ((UITapGestureRecognizer) -> Void)?
    ) {
        self.init()
        numberOfTapsRequired = tapCount
        #if os(iOS)
            numberOfTouchesRequired = fingerCount
        #endif

        tapAction = action
        addTarget(self, action: #selector(BlockTap.didTap(_:)))
    }

    /// 识别到点击时回调，执行点击闭包
    @objc open func didTap(_ tap: UITapGestureRecognizer) {
        tapAction? (tap)
    }
}
