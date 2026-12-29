//
//  UIViewAnimate.swift
//  HMCoreKit
//
//  UIView 扩展：弹簧、气泡、抖动与淡入淡出动画（部分实现参考 EZSwiftExtensions）
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

private let UIViewAnimationDuration: TimeInterval = 1
private let UIViewAnimationSpringDamping: CGFloat = 0.5
private let UIViewAnimationSpringVelocity: CGFloat = 0.5

public extension UIView {
    // MARK: - 弹簧动画

    /// 执行弹簧动画（阻尼 0.5、初速度 0.5）
    ///
    /// - Parameters:
    ///   - duration: 动画时长，默认 1 秒
    ///   - animations: 动画闭包
    ///   - completion: 完成回调，参数表示动画是否正常结束；视图未在窗口中时可能以 `false` 回调
    static func hm_spring(duration: TimeInterval = 1,
                          animations: @escaping (() -> Void),
                          completion: ((Bool) -> Void)? = nil) {
        UIView.animate(
            withDuration: duration,
            delay: 0,
            usingSpringWithDamping: UIViewAnimationSpringDamping,
            initialSpringVelocity: UIViewAnimationSpringVelocity,
            options: UIView.AnimationOptions.allowAnimatedContent,
            animations: animations,
            completion: completion
        )
    }

    // MARK: - 气泡动画

    /// 气泡效果：先放大到 1.1 倍，再弹簧回弹到原始大小
    func hm_pop() {
        hm_scale(x: 1.1, y: 1.1)
        UIView.hm_spring(duration: 0.2, animations: {
            self.hm_scale(x: 1, y: 1)
        })
    }

    /// 大气泡效果：先放大到 1.25 倍，再弹簧回弹到原始大小
    func hm_popBig() {
        hm_scale(x: 1.25, y: 1.25)
        UIView.hm_spring(duration: 0.2, animations: {
            self.hm_scale(x: 1, y: 1)
        })
    }

    /// 缩小回弹效果：先缩小到 0.9 倍，再恢复到原始大小
    func hm_reversePop() {
        hm_scale(x: 0.9, y: 0.9)
        UIView.animate(withDuration: 0.05, delay: 0, options: .allowUserInteraction, animations: {
            self.hm_scale(x: 1, y: 1)
        }, completion: { _ in })
    }

    // MARK: - 抖动动画

    /// 水平左右抖动（±5pt 平移关键帧，自动往返）
    ///
    /// - Parameter times: 重复次数
    func hm_shakeViewForTimes(_ times: Int) {
        let anim = CAKeyframeAnimation(keyPath: "transform")
        anim.values = [
            NSValue(caTransform3D: CATransform3DMakeTranslation(-5, 0, 0)),
            NSValue(caTransform3D: CATransform3DMakeTranslation(5, 0, 0)),
        ]
        anim.autoreverses = true
        anim.repeatCount = Float(times)
        anim.duration = 7 / 100
        layer.add(anim, forKey: nil)
    }
}

/// 淡入淡出默认时长（0.4 秒）
public let UIViewDefaultFadeDuration: TimeInterval = 0.4

public extension UIView {
    // MARK: - 淡入淡出

    /// 淡入（alpha 渐变到 1）
    ///
    /// - Parameters:
    ///   - duration: 动画时长，默认 ``UIViewDefaultFadeDuration``
    ///   - delay: 延迟时间，默认 0
    ///   - completion: 完成回调，参数表示动画是否正常结束
    func hm_fadeIn(_ duration: TimeInterval? = UIViewDefaultFadeDuration, delay: TimeInterval? = 0.0, completion: ((Bool) -> Void)? = nil) {
        hm_fadeTo(1.0, duration: duration, delay: delay, completion: completion)
    }

    /// 淡出（alpha 渐变到 0）
    ///
    /// - Parameters:
    ///   - duration: 动画时长，默认 ``UIViewDefaultFadeDuration``
    ///   - delay: 延迟时间，默认 0
    ///   - completion: 完成回调，参数表示动画是否正常结束
    func hm_fadeOut(_ duration: TimeInterval? = UIViewDefaultFadeDuration, delay: TimeInterval? = 0.0, completion: ((Bool) -> Void)? = nil) {
        hm_fadeTo(0.0, duration: duration, delay: delay, completion: completion)
    }

    /// alpha 渐变到指定值
    ///
    /// - Parameters:
    ///   - value: 目标透明度（0～1）
    ///   - duration: 动画时长，默认 ``UIViewDefaultFadeDuration``
    ///   - delay: 延迟时间，默认 0
    ///   - completion: 完成回调，参数表示动画是否正常结束
    func hm_fadeTo(_ value: CGFloat, duration: TimeInterval? = UIViewDefaultFadeDuration, delay: TimeInterval? = 0.0, completion: ((Bool) -> Void)? = nil) {
        UIView.animate(withDuration: duration ?? UIViewDefaultFadeDuration, delay: delay ?? 0, options: .curveEaseInOut, animations: {
            self.alpha = value
        }, completion: completion)
    }
}
