//
//  UIButtonExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIButtonExtensionTest: XCTestCase {

    override func setUp() {
        super.setUp()
        XCTAssertTrue(Thread.isMainThread, "UIButton 相关测试必须在主线程运行")
    }

    /// 无宿主单元测试中没有运行中的 UIApplication，`sendActions(for:)` 不会分发事件，
    /// 这里直接调用 @objc 的 targetAction 验证闭包绑定与去重逻辑
    private func triggerTargetAction(on button: UIButton) {
        let selector = NSSelectorFromString("targetAction:")
        _ = button.perform(selector, with: button)
    }

    // MARK: - hm_target

    func testTarget_calledOnce_firesOnce() {
        let button = UIButton(frame: CGRect(x: 0, y: 0, width: 100, height: 44))
        var count = 0
        button.hm_target { count += 1 }

        let actions = button.actions(forTarget: button, forControlEvent: .touchUpInside)
        XCTAssertEqual(actions?.count, 1)
        triggerTargetAction(on: button)

        XCTAssertEqual(count, 1)
    }

    func testTarget_calledTwice_replacesClosureAndFiresOnce() {
        let button = UIButton(frame: CGRect(x: 0, y: 0, width: 100, height: 44))
        var firstCount = 0
        var secondCount = 0
        button.hm_target { firstCount += 1 }
        button.hm_target { secondCount += 1 }

        let actions = button.actions(forTarget: button, forControlEvent: .touchUpInside)
        XCTAssertEqual(actions?.count, 1)
        triggerTargetAction(on: button)

        // 旧闭包被替换，不应被调用；新闭包只应触发一次（原实现会注册多次并重复触发）
        XCTAssertEqual(firstCount, 0)
        XCTAssertEqual(secondCount, 1)
    }

    func testTarget_calledThreeTimes_stillFiresOnce() {
        let button = UIButton()
        var count = 0
        for _ in 0..<3 {
            button.hm_target { count += 1 }
        }

        let actions = button.actions(forTarget: button, forControlEvent: .touchUpInside)
        XCTAssertEqual(actions?.count, 1)
        triggerTargetAction(on: button)

        XCTAssertEqual(count, 1)
    }

    // MARK: - hm_startSMSWithDuration / hm_cancelTimer

    func testStartSMSWithDuration_disablesButtonImmediately() {
        let button = UIButton(frame: CGRect(x: 0, y: 0, width: 120, height: 44))
        button.backgroundColor = .blue

        button.hm_startSMSWithDuration(duration: 60, disableBackGroudColor: .gray, disableTitleColor: .yellow)

        XCTAssertFalse(button.isEnabled)
        XCTAssertEqual(button.title(for: .disabled), "重新获取60")
        XCTAssertTrue(button.backgroundColor?.isEqual(UIColor.gray) == true)
        let disabledTitleColor = button.titleColor(for: .disabled)
        XCTAssertTrue(disabledTitleColor?.isEqual(UIColor.yellow) == true)

        // 清理，避免定时器在测试结束后继续运行
        button.hm_cancelTimer(backgroundColor: .blue)
        XCTAssertTrue(button.isEnabled)
        XCTAssertTrue(button.backgroundColor?.isEqual(UIColor.blue) == true)
    }

    func testStartSMSWithDuration_zeroDuration_enablesButton() {
        let button = UIButton()
        button.isEnabled = false

        button.hm_startSMSWithDuration(duration: 0)

        XCTAssertTrue(button.isEnabled)
    }

    func testStartSMSWithDuration_calledTwice_restartsCountdownFromLatestDuration() {
        let button = UIButton()

        button.hm_startSMSWithDuration(duration: 60)
        XCTAssertEqual(button.title(for: .disabled), "重新获取60")

        button.hm_startSMSWithDuration(duration: 5)
        XCTAssertEqual(button.title(for: .disabled), "重新获取5")
        XCTAssertFalse(button.isEnabled)

        button.hm_cancelTimer(backgroundColor: .white)
        XCTAssertTrue(button.isEnabled)
    }

    func testStartSMSWithDuration_finishesAndRestoresBackground() {
        let button = UIButton()
        button.backgroundColor = .blue

        let exp = expectation(description: "倒计时结束")
        button.hm_startSMSWithDuration(duration: 1, disableBackGroudColor: .gray, disableTitleColor: .white)
        XCTAssertFalse(button.isEnabled)
        XCTAssertEqual(button.title(for: .disabled), "重新获取1")

        // 1 秒后定时器触发恢复态
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 3.0)

        XCTAssertTrue(button.isEnabled)
        XCTAssertTrue(button.backgroundColor?.isEqual(UIColor.blue) == true)
    }

    func testCancelTimer_fromBackgroundThread_restoresOnMainThread() {
        let button = UIButton()
        button.backgroundColor = .blue
        button.hm_startSMSWithDuration(duration: 30)
        XCTAssertFalse(button.isEnabled)

        let exp = expectation(description: "主线程恢复")
        DispatchQueue.global().async {
            button.hm_cancelTimer(backgroundColor: .blue)
            DispatchQueue.main.async {
                XCTAssertTrue(button.isEnabled)
                XCTAssertTrue(button.backgroundColor?.isEqual(UIColor.blue) == true)
                exp.fulfill()
            }
        }
        wait(for: [exp], timeout: 2.0)
    }

    // MARK: - hm_setBackgroundColor(_:forState:)

    func testSetBackgroundColor_setsBackgroundImage() {
        let button = UIButton()

        button.hm_setBackgroundColor(.red, forState: .normal)

        XCTAssertNotNil(button.backgroundImage(for: .normal))
    }

    func testSetBackgroundColor_differentStates() {
        let button = UIButton()

        button.hm_setBackgroundColor(.red, forState: .normal)
        button.hm_setBackgroundColor(.blue, forState: .highlighted)

        XCTAssertNotNil(button.backgroundImage(for: .normal))
        XCTAssertNotNil(button.backgroundImage(for: .highlighted))
    }

    // MARK: - 图片属性

    func testImageProperties_setAndGet() {
        let button = UIButton()
        let normal = UIImage(color: .red, size: CGSize(width: 1, height: 1))
        let disabled = UIImage(color: .green, size: CGSize(width: 1, height: 1))
        let highlighted = UIImage(color: .blue, size: CGSize(width: 1, height: 1))
        let selected = UIImage(color: .yellow, size: CGSize(width: 1, height: 1))

        button.hm_imageForNormal = normal
        button.hm_imageForDisabled = disabled
        button.hm_imageForHighlighted = highlighted
        button.hm_imageForSelected = selected

        XCTAssertTrue(button.hm_imageForNormal === normal)
        XCTAssertTrue(button.hm_imageForDisabled === disabled)
        XCTAssertTrue(button.hm_imageForHighlighted === highlighted)
        XCTAssertTrue(button.hm_imageForSelected === selected)
    }

    func testImageProperties_defaultNil() {
        let button = UIButton()
        XCTAssertNil(button.hm_imageForNormal)
        XCTAssertNil(button.hm_imageForDisabled)
        XCTAssertNil(button.hm_imageForHighlighted)
        XCTAssertNil(button.hm_imageForSelected)
    }

    // MARK: - 标题颜色属性

    func testTitleColorProperties_setAndGet() {
        let button = UIButton()

        button.hm_titleColorForNormal = .red
        button.hm_titleColorForDisabled = .green
        button.hm_titleColorForHighlighted = .blue
        button.hm_titleColorForSelected = .yellow

        XCTAssertEqual(button.hm_titleColorForNormal, .red)
        XCTAssertEqual(button.hm_titleColorForDisabled, .green)
        XCTAssertEqual(button.hm_titleColorForHighlighted, .blue)
        XCTAssertEqual(button.hm_titleColorForSelected, .yellow)
    }

    // MARK: - 标题属性

    func testTitleProperties_setAndGet() {
        let button = UIButton()

        button.hm_titleForNormal = "normal"
        button.hm_titleForDisabled = "disabled"
        button.hm_titleForHighlighted = "highlighted"
        button.hm_titleForSelected = "selected"

        XCTAssertEqual(button.hm_titleForNormal, "normal")
        XCTAssertEqual(button.hm_titleForDisabled, "disabled")
        XCTAssertEqual(button.hm_titleForHighlighted, "highlighted")
        XCTAssertEqual(button.hm_titleForSelected, "selected")
    }
}

