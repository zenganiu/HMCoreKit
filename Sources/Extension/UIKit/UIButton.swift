//
//  Ex_Button.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/20.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// 关联对象 key：使用 UInt8 地址，避免用 String 静态变量取地址产生的编译告警
private enum HMButtonAssociatedKeys {
    static var timerKey: UInt8 = 0
    static var targetClosureKey: UInt8 = 0
}

// MARK: - 倒计时器

public extension UIButton {
    // MARK: - 取消按钮倒计时

    /// 取消按钮倒计时
    /// - Parameter backgroundColor: 按钮背景颜色
    func hm_cancelTimer(backgroundColor: UIColor) {
        let cancel = { [weak self] in
            guard let self = self else { return }
            self.isEnabled = true
            self.backgroundColor = backgroundColor
            self.timer?.invalidate()
            self.timer = nil
        }
        if Thread.isMainThread {
            cancel()
        } else {
            DispatchQueue.main.async(execute: cancel)
        }
    }

    /// 通过关联属性给 UIButton 添加一个 timer 属性，主要用来取消定时
    private var timer: Timer? {
        get {
            return objc_getAssociatedObject(self, &HMButtonAssociatedKeys.timerKey) as? Timer
        }
        set {
            objc_setAssociatedObject(self, &HMButtonAssociatedKeys.timerKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    // MARK: - 开启倒计时

    /// 开启倒计时（重复调用会先取消上一次倒计时）
    /// - Parameters:
    ///   - duration: 时间(秒)
    ///   - disableBackGroudColor: 按钮不可点击时背景颜色
    ///   - disableTitleColor: 按钮不可点击时文本颜色
    func hm_startSMSWithDuration(duration: Int,
                                 disableBackGroudColor: UIColor = .gray,
                                 disableTitleColor: UIColor = .white) {
        let start = { [weak self] in
            guard let self = self else { return }
            // 取消上一次可能仍在运行的倒计时，避免多个定时器并发
            self.timer?.invalidate()
            self.timer = nil

            guard duration > 0 else {
                self.isEnabled = true
                return
            }

            let normalBGColor = self.backgroundColor
            var remaining = duration - 1
            // 立即进入禁用态，显示第一秒的文案
            self.isEnabled = false
            self.setTitle("重新获取\(duration)", for: .disabled)
            self.setTitleColor(disableTitleColor, for: .disabled)
            self.backgroundColor = disableBackGroudColor

            // Timer 固定在主 RunLoop 上执行，状态读写都在主线程，不存在并发问题
            let t = Timer(timeInterval: 1, repeats: true) { [weak self] timer in
                guard let self = self else {
                    timer.invalidate()
                    return
                }
                if remaining > 0 {
                    self.isEnabled = false
                    self.setTitle("重新获取\(remaining)", for: .disabled)
                    self.setTitleColor(disableTitleColor, for: .disabled)
                    self.backgroundColor = disableBackGroudColor
                    remaining -= 1
                } else {
                    timer.invalidate()
                    self.isEnabled = true
                    self.backgroundColor = normalBGColor
                    if self.timer === timer {
                        self.timer = nil
                    }
                }
            }
            self.timer = t
            RunLoop.main.add(t, forMode: .common)
        }
        if Thread.isMainThread {
            start()
        } else {
            DispatchQueue.main.async(execute: start)
        }
    }
}

// MARK: - 点击事件闭包

public extension UIButton {
    typealias UIButtonTargetClosure = () -> Void

    private class ClosureWrapper: NSObject {
        let closure: UIButtonTargetClosure
        init(_ closure: @escaping UIButtonTargetClosure) {
            self.closure = closure
        }
    }

    private var targetClosure: UIButtonTargetClosure? {
        get {
            guard let closureWrapper = objc_getAssociatedObject(self, &HMButtonAssociatedKeys.targetClosureKey) as? ClosureWrapper else { return nil }
            return closureWrapper.closure
        }
        set(newValue) {
            if let newValue = newValue {
                objc_setAssociatedObject(self, &HMButtonAssociatedKeys.targetClosureKey, ClosureWrapper(newValue), objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            } else {
                objc_setAssociatedObject(self, &HMButtonAssociatedKeys.targetClosureKey, nil, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
    }

    /// 按钮点击事件（多次调用只保留最后一次回调，不会重复触发）
    /// - Parameter action: 点击事件回调闭包
    func hm_target(_ action: @escaping UIButtonTargetClosure) {
        targetClosure = action
        // UIControl 不会对相同的 target/action 去重，重复调用会触发多次，先移除旧的
        removeTarget(self, action: #selector(UIButton.targetAction(_:)), for: .touchUpInside)
        addTarget(self, action: #selector(UIButton.targetAction(_:)), for: .touchUpInside)
    }

    @objc private func targetAction(_ sender: UIButton) {
        guard let targetClosure = targetClosure else { return }
        targetClosure()
    }
}

// MARK: - 属性

public extension UIButton {
    // MARK: - 设置背景色

    /// 设置背景色
    /// - Parameter color: 颜色
    /// - Parameter forState: 状态
    func hm_setBackgroundColor(_ color: UIColor, forState: UIControl.State) {
        UIGraphicsBeginImageContext(CGSize(width: 1, height: 1))
        UIGraphicsGetCurrentContext()?.setFillColor(color.cgColor)
        UIGraphicsGetCurrentContext()?.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        let colorImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        setBackgroundImage(colorImage, for: forState)
    }

    // MARK: - 设置/获取按钮不可用图片

    /// 设置/获取按钮不可用图片
    var hm_imageForDisabled: UIImage? {
        get {
            return image(for: .disabled)
        }
        set {
            setImage(newValue, for: .disabled)
        }
    }

    // MARK: - 设置/获取按钮高亮图片

    /// 设置/获取按钮高亮图片
    var hm_imageForHighlighted: UIImage? {
        get {
            return image(for: .highlighted)
        }
        set {
            setImage(newValue, for: .highlighted)
        }
    }

    // MARK: - 设置/获取按钮正常图片

    /// 设置/获取按钮正常图片
    var hm_imageForNormal: UIImage? {
        get {
            return image(for: .normal)
        }
        set {
            setImage(newValue, for: .normal)
        }
    }

    // MARK: - 设置/获取按钮选择图片

    /// 设置/获取按钮选择图片
    var hm_imageForSelected: UIImage? {
        get {
            return image(for: .selected)
        }
        set {
            setImage(newValue, for: .selected)
        }
    }

    // MARK: - 设置/获取按钮不可用标题

    /// 设置/获取按钮不可用标题
    var hm_titleColorForDisabled: UIColor? {
        get {
            return titleColor(for: .disabled)
        }
        set {
            setTitleColor(newValue, for: .disabled)
        }
    }

    // MARK: - 设置/获取按钮高亮标题

    /// 设置/获取按钮高亮标题
    var hm_titleColorForHighlighted: UIColor? {
        get {
            return titleColor(for: .highlighted)
        }
        set {
            setTitleColor(newValue, for: .highlighted)
        }
    }

    // MARK: - 设置/获取按钮正常标题

    /// 设置/获取按钮正常标题
    var hm_titleColorForNormal: UIColor? {
        get {
            return titleColor(for: .normal)
        }
        set {
            setTitleColor(newValue, for: .normal)
        }
    }

    // MARK: - 设置/获取按钮标题选择颜色

    /// 设置/获取按钮标题选择颜色
    var hm_titleColorForSelected: UIColor? {
        get {
            return titleColor(for: .selected)
        }
        set {
            setTitleColor(newValue, for: .selected)
        }
    }

    // MARK: - 设置/获取按钮不可用时标题

    /// 设置/获取按钮不可用时标题
    var hm_titleForDisabled: String? {
        get {
            return title(for: .disabled)
        }
        set {
            setTitle(newValue, for: .disabled)
        }
    }

    // MARK: - 设置/获取按钮高亮时标题

    /// 设置/获取按钮高亮时标题
    var hm_titleForHighlighted: String? {
        get {
            return title(for: .highlighted)
        }
        set {
            setTitle(newValue, for: .highlighted)
        }
    }

    // MARK: - 设置/获取按钮通用时标题

    /// 设置/获取按钮通用时标题
    var hm_titleForNormal: String? {
        get {
            return title(for: .normal)
        }
        set {
            setTitle(newValue, for: .normal)
        }
    }

    // MARK: - 设置/获取按钮选中时标题

    /// 设置/获取按钮选中时标题
    var hm_titleForSelected: String? {
        get {
            return title(for: .selected)
        }
        set {
            setTitle(newValue, for: .selected)
        }
    }
}
