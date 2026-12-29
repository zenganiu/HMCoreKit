//
//  BlockButtonTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class BlockButtonTest: XCTestCase {

    // 无宿主单元测试中没有运行中的 UIApplication，sendActions(for:) 不会分发事件，
    // 行为验证直接调用 @objc 方法，事件与方法名的绑定用 actions(forTarget:forControlEvent:) 断言

    // MARK: - 初始化

    func testDefaultInit_registersTargetActions() {
        let button = BlockButton()
        XCTAssertTrue(button.actions(forTarget: button, forControlEvent: .touchUpInside)?.contains("didPressed:") == true)
        XCTAssertTrue(button.actions(forTarget: button, forControlEvent: .touchDown)?.contains("highlight") == true)
        XCTAssertTrue(button.actions(forTarget: button, forControlEvent: .touchDragEnter)?.contains("highlight") == true)
        XCTAssertTrue(button.actions(forTarget: button, forControlEvent: .touchUpOutside)?.contains("unhighlight") == true)
        XCTAssertTrue(button.actions(forTarget: button, forControlEvent: .touchCancel)?.contains("unhighlight") == true)
    }

    func testDefaultInit_hasZeroFrameAndTitleColors() {
        let button = BlockButton()
        XCTAssertEqual(button.frame, .zero)
        XCTAssertEqual(button.titleColor(for: .normal), .black)
        XCTAssertEqual(button.titleColor(for: .selected), .blue)
    }

    func testInitWithFrameComponents_setsFrame() {
        let button = BlockButton(x: 1, y: 2, w: 30, h: 40)
        XCTAssertEqual(button.frame, CGRect(x: 1, y: 2, width: 30, height: 40))
    }

    func testInitWithFrameComponentsAndAction_firesActionWhenPressed() {
        var invoked = false
        let button = BlockButton(x: 0, y: 0, w: 10, h: 10, action: { _ in invoked = true })

        button.didPressed(button)

        XCTAssertTrue(invoked)
    }

    func testInitWithAction_firesActionWhenPressed() {
        var invoked = false
        let button = BlockButton(action: { _ in invoked = true })

        button.didPressed(button)

        XCTAssertTrue(invoked)
    }

    func testInitWithFrame_setsFrame() {
        let button = BlockButton(frame: CGRect(x: 5, y: 5, width: 20, height: 20))
        XCTAssertEqual(button.frame, CGRect(x: 5, y: 5, width: 20, height: 20))
    }

    func testInitWithFrameAndAction_firesAction() {
        var received: BlockButton?
        let button = BlockButton(frame: .zero) { received = $0 }

        button.didPressed(button)

        XCTAssertTrue(received === button)
    }

    // MARK: - addAction(_:)

    func testAddAction_replacesExistingAction() {
        var firstInvoked = false
        var secondInvoked = false
        let button = BlockButton(action: { _ in firstInvoked = true })

        button.addAction { _ in secondInvoked = true }
        button.didPressed(button)

        XCTAssertFalse(firstInvoked)
        XCTAssertTrue(secondInvoked)
    }

    // MARK: - didPressed(_:)

    func testDidPressed_invokesAction() {
        var count = 0
        let button = BlockButton()
        button.action = { _ in count += 1 }

        button.didPressed(button)

        XCTAssertEqual(count, 1)
    }

    func testDidPressed_withoutAction_doesNotCrash() {
        let button = BlockButton()
        button.didPressed(button)
        XCTAssertNil(button.highlightLayer)
    }

    // MARK: - highlight() / unhighlight()

    func testHighlight_addsHighlightLayer() {
        let button = BlockButton(frame: CGRect(x: 0, y: 0, width: 50, height: 20))
        button.action = { _ in }

        button.highlight()

        XCTAssertNotNil(button.highlightLayer)
        XCTAssertEqual(button.highlightLayer?.backgroundColor, UIColor.black.cgColor)
        XCTAssertEqual(button.highlightLayer?.opacity, 0.5)
    }

    func testHighlight_withoutAction_doesNothing() {
        let button = BlockButton(frame: CGRect(x: 0, y: 0, width: 50, height: 20))

        button.highlight()

        XCTAssertNil(button.highlightLayer)
    }

    func testUnhighlight_removesHighlightLayer() {
        let button = BlockButton(frame: CGRect(x: 0, y: 0, width: 50, height: 20))
        button.action = { _ in }
        button.highlight()

        button.unhighlight()

        XCTAssertNil(button.highlightLayer)
    }

    func testHighlightAndUnhighlight_togglesHighlightLayer() {
        let button = BlockButton(frame: CGRect(x: 0, y: 0, width: 50, height: 20))
        button.action = { _ in }

        button.highlight()
        XCTAssertNotNil(button.highlightLayer)

        button.unhighlight()
        XCTAssertNil(button.highlightLayer)
    }
}
