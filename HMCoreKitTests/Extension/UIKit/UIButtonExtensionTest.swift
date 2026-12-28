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
}

