//
//  BlockSwipe.swift
//  HMCoreKit
//
//  支持闭包回调的轻扫手势
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// 以闭包回调的轻扫手势
open class BlockSwipe: UISwipeGestureRecognizer {
    /// 轻扫手势闭包
    private var swipeAction: ((UISwipeGestureRecognizer) -> Void)?

    override public init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
    }

    /// 以闭包创建轻扫手势
    ///
    /// - Parameters:
    ///   - direction: 轻扫方向
    ///   - fingerCount: 需要的手指数量，默认 1
    ///   - action: 轻扫事件闭包
    public convenience init(
        direction: UISwipeGestureRecognizer.Direction,
        fingerCount: Int = 1,
        action: ((UISwipeGestureRecognizer) -> Void)?
    ) {
        self.init()
        self.direction = direction

        #if os(iOS)

            numberOfTouchesRequired = fingerCount

        #endif

        swipeAction = action
        addTarget(self, action: #selector(BlockSwipe.didSwipe(_:)))
    }

    /// 识别到轻扫时回调，执行轻扫闭包
    @objc open func didSwipe(_ swipe: UISwipeGestureRecognizer) {
        swipeAction? (swipe)
    }
}
