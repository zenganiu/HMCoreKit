//
//  BlockLongPress.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// 长按手势
open class BlockLongPress: UILongPressGestureRecognizer {
    
    /// 长按手势事件闭包
    private var longPressAction: ((UILongPressGestureRecognizer) -> Void)?

    public override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
    }

    /// - Parameters:
    ///   - minimumPressDuration: 长按时长（秒），默认保持历史行为的 2 秒；系统默认为 0.5，按需传入
    ///   - action: 长按事件闭包（仅在 .began 时回调一次）
    public convenience init(minimumPressDuration: TimeInterval = 2,
                            action: ((UILongPressGestureRecognizer) -> Void)?) {
        self.init()
        longPressAction = action
        addTarget(self, action: #selector(BlockLongPress.didLongPressed(_:)))
        self.minimumPressDuration = minimumPressDuration
    }

    @objc public func didLongPressed(_ longPress: UILongPressGestureRecognizer) {
        if longPress.state == UIGestureRecognizer.State.began {
            longPressAction?(longPress)
        }
    }
}
