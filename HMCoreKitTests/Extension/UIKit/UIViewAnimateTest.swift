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
        }, completion: { finished in
            XCTAssertTrue(finished)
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
        let view = UIView()
        view.hm_shakeViewForTimes(3)
        XCTAssertNotNil(view.layer.animation(forKey: "transform"))
        view.layer.removeAllAnimations()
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
        view.hm_fadeTo(0.5, duration: 0.05, completion: { finished in
            XCTAssertTrue(finished)
            exp.fulfill()
        })
        wait(for: [exp], timeout: 5)
    }

    func testDefaultFadeDuration() {
        XCTAssertEqual(UIViewDefaultFadeDuration, 0.4)
    }
}
