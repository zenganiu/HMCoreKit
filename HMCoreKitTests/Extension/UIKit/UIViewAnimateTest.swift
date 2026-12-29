//
//  UIViewAnimateTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIViewAnimateTest: XCTestCase {

    // MARK: - hm_spring

    func testSpring_runsAnimationsAndCompletion() {
        let view = UIView()
        let exp = expectation(description: "弹簧动画完成")
        var animationExecuted = false

        UIView.hm_spring(duration: 0.05, animations: {
            animationExecuted = true
            view.alpha = 0
        }, completion: { _ in
            // 视图未挂 window 时 UIKit 可能以 finished = false 回调，这里只验证 completion 被调用
            exp.fulfill()
        })

        wait(for: [exp], timeout: 5)
        XCTAssertTrue(animationExecuted)
        XCTAssertEqual(view.alpha, 0)
    }

    func testSpring_withoutCompletion_doesNotCrash() {
        let view = UIView()
        UIView.hm_spring(duration: 0, animations: {
            view.alpha = 0.5
        })
    }

    // MARK: - hm_pop / hm_popBig / hm_reversePop

    /// 动画结束后模型层的 transform 应回到 1（动画闭包里调用 hm_scale(x:1,y:1)）
    private func assertScaleRestored(after action: (UIView) -> Void) {
        let view = UIView()
        action(view)

        let exp = expectation(description: "缩放动画结束")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 5)

        XCTAssertEqual(view.layer.transform.m11, 1, accuracy: 0.0001)
        XCTAssertEqual(view.layer.transform.m22, 1, accuracy: 0.0001)
    }

    func testPop_restoresScale() {
        assertScaleRestored { $0.hm_pop() }
    }

    func testPopBig_restoresScale() {
        assertScaleRestored { $0.hm_popBig() }
    }

    func testReversePop_restoresScale() {
        assertScaleRestored { $0.hm_reversePop() }
    }

    // MARK: - hm_shakeViewForTimes(_:)

    func testShakeView_addsKeyframeAnimation() {
        // 无渲染宿主的测试进程里 CA 不会保留显式动画，animationKeys 恒为空。
        // 用 layerClass spy 直接捕获添加的动画，验证库生成的动画配置。
        let view = HMAnimationSpyView(frame: CGRect(x: 0, y: 0, width: 100, height: 40))

        view.hm_shakeViewForTimes(3)

        let anim = view.spyLayer.addedAnimation as? CAKeyframeAnimation
        XCTAssertNotNil(anim)
        XCTAssertEqual(anim?.keyPath, "transform")
        // 实现为左右平移两帧 + autoreverses，重复次数由 times 控制
        XCTAssertEqual(anim?.values?.count, 2)
        XCTAssertEqual(anim?.duration ?? 0, 0.07, accuracy: 0.0001)
        XCTAssertEqual(anim?.repeatCount, 3)
        XCTAssertTrue(anim?.autoreverses ?? false)

        // 两帧分别是 x = -5 / +5 的平移（CATransform3D 的 m41 为 x 平移量）
        if let values = anim?.values as? [NSValue], values.count == 2 {
            XCTAssertEqual(values[0].caTransform3DValue.m41, -5, accuracy: 0.0001)
            XCTAssertEqual(values[1].caTransform3DValue.m41, 5, accuracy: 0.0001)
        } else {
            XCTFail("values 应为两个 NSValue(caTransform3D:) 平移帧")
        }
    }

    // MARK: - hm_fadeIn / hm_fadeOut / hm_fadeTo

    func testFadeIn_setsAlphaToOne() {
        let view = UIView()
        view.alpha = 0
        view.hm_fadeIn(0)
        XCTAssertEqual(view.alpha, 1, accuracy: 0.0001)
    }

    func testFadeOut_setsAlphaToZero() {
        let view = UIView()
        view.hm_fadeOut(0)
        XCTAssertEqual(view.alpha, 0, accuracy: 0.0001)
    }

    func testFadeTo_setsGivenAlpha() {
        let view = UIView()
        view.hm_fadeTo(0.35, duration: 0)
        XCTAssertEqual(view.alpha, 0.35, accuracy: 0.0001)
    }

    func testFadeTo_callsCompletion() {
        let view = UIView()
        let exp = expectation(description: "fade 完成")
        view.hm_fadeTo(0.5, duration: 0.05, completion: { _ in
            exp.fulfill()
        })
        wait(for: [exp], timeout: 5)
    }

    func testDefaultFadeDuration() {
        XCTAssertEqual(UIViewDefaultFadeDuration, 0.4)
    }
}

/// 捕获 layer.add 的动画，避免测试宿主中 CA 动画被立即移除导致无法断言
private final class HMAnimationSpyLayer: CALayer {
    private(set) var addedAnimation: CAAnimation?

    override func add(_ anim: CAAnimation, forKey key: String?) {
        addedAnimation = anim
    }
}

private final class HMAnimationSpyView: UIView {
    override class var layerClass: AnyClass { HMAnimationSpyLayer.self }
    var spyLayer: HMAnimationSpyLayer {
        // layerClass 已指定，强制转换安全
        layer as! HMAnimationSpyLayer
    }
}
