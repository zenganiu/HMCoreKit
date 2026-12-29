//
//  UIViewGestrue.swift
//  HMCoreKit
//
//  UIView 扩展：Selector 与闭包两种形式的手势添加
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//

#if canImport(UIKit)
import UIKit

public extension UIView {
    // MARK: - 点击手势

    /// 添加点击手势（Selector 形式），并自动开启用户交互
    ///
    /// - Parameters:
    ///   - tapNumber: 需要的点击次数，默认 1
    ///   - target: 响应目标
    ///   - action: 响应方法
    func hm_addTapGesture(tapNumber: Int = 1, target: AnyObject, action: Selector) {
        let tap = UITapGestureRecognizer(target: target, action: action)
        tap.numberOfTapsRequired = tapNumber
        addGestureRecognizer(tap)
        isUserInteractionEnabled = true
    }

    /// 添加点击手势（闭包形式），并自动开启用户交互
    ///
    /// - Important: view 持有手势、手势持有闭包，闭包内引用 view/控制器时请使用 `[weak self]` 避免循环引用
    /// - Parameters:
    ///   - tapNumber: 需要的点击次数，默认 1
    ///   - action: 响应回调，参数为手势对象
    func hm_addTapGesture(tapNumber: Int = 1, action: ((UITapGestureRecognizer) -> Void)?) {
        let tap = BlockTap(tapCount: tapNumber, fingerCount: 1, action: action)
        addGestureRecognizer(tap)
        isUserInteractionEnabled = true
    }

    // MARK: - 轻扫手势

    /// 添加轻扫手势（Selector 形式），并自动开启用户交互
    ///
    /// - Parameters:
    ///   - direction: 轻扫方向
    ///   - numberOfTouches: 需要的手指数量，默认 1
    ///   - target: 响应目标
    ///   - action: 响应方法
    func hm_addSwipeGesture(direction: UISwipeGestureRecognizer.Direction, numberOfTouches: Int = 1, target: AnyObject, action: Selector) {
        let swipe = UISwipeGestureRecognizer(target: target, action: action)
        swipe.direction = direction
        #if os(iOS)
        swipe.numberOfTouchesRequired = numberOfTouches
        #endif
        addGestureRecognizer(swipe)
        isUserInteractionEnabled = true
    }

    /// 添加轻扫手势（闭包形式），并自动开启用户交互
    ///
    /// - Important: 闭包内引用 view/控制器时请使用 `[weak self]` 避免循环引用
    /// - Parameters:
    ///   - direction: 轻扫方向
    ///   - numberOfTouches: 需要的手指数量，默认 1
    ///   - action: 响应回调，参数为手势对象
    func hm_addSwipeGesture(direction: UISwipeGestureRecognizer.Direction, numberOfTouches: Int = 1, action: ((UISwipeGestureRecognizer) -> Void)?) {
        let swipe = BlockSwipe(direction: direction, fingerCount: numberOfTouches, action: action)
        addGestureRecognizer(swipe)
        isUserInteractionEnabled = true
    }

    // MARK: - 拖动手势

    /// 添加拖动手势（Selector 形式），并自动开启用户交互
    func hm_addPanGesture(target: AnyObject, action: Selector) {
        let pan = UIPanGestureRecognizer(target: target, action: action)
        addGestureRecognizer(pan)
        isUserInteractionEnabled = true
    }

    /// 添加拖动手势（闭包形式），并自动开启用户交互
    ///
    /// - Important: 闭包内引用 view/控制器时请使用 `[weak self]` 避免循环引用
    func hm_addPanGesture(action: ((UIPanGestureRecognizer) -> Void)?) {
        let pan = BlockPan(action: action)
        addGestureRecognizer(pan)
        isUserInteractionEnabled = true
    }

    // MARK: - 捏合手势

    #if os(iOS)
    /// 添加捏合手势（Selector 形式），并自动开启用户交互
    func hm_addPinchGesture(target: AnyObject, action: Selector) {
        let pinch = UIPinchGestureRecognizer(target: target, action: action)
        addGestureRecognizer(pinch)
        isUserInteractionEnabled = true
    }
    #endif

    #if os(iOS)
    /// 添加捏合手势（闭包形式），并自动开启用户交互
    ///
    /// - Important: 闭包内引用 view/控制器时请使用 `[weak self]` 避免循环引用
    func hm_addPinchGesture(action: ((UIPinchGestureRecognizer) -> Void)?) {
        let pinch = BlockPinch(action: action)
        addGestureRecognizer(pinch)
        isUserInteractionEnabled = true
    }
    #endif

    // MARK: - 长按手势

    /// 添加长按手势（Selector 形式），并自动开启用户交互
    func hm_addLongPressGesture(target: AnyObject, action: Selector) {
        let longPress = UILongPressGestureRecognizer(target: target, action: action)
        addGestureRecognizer(longPress)
        isUserInteractionEnabled = true
    }

    /// 添加长按手势（闭包形式），并自动开启用户交互
    ///
    /// - Note: 默认长按时长见 `BlockLongPress` 的 `minimumPressDuration` 参数
    /// - Important: 闭包内引用 view/控制器时请使用 `[weak self]` 避免循环引用
    func hm_addLongPressGesture(action: ((UILongPressGestureRecognizer) -> Void)?) {
        let longPress = BlockLongPress(action: action)
        addGestureRecognizer(longPress)
        isUserInteractionEnabled = true
    }
}
#endif
