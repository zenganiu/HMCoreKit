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

    // MARK: - 初始化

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

    func testInitWithFrameComponentsAndAction_keepsAction() {
        var invoked = false
        let button = BlockButton(x: 0, y: 0, w: 10, h: 10, action: { _ in invoked = true })

        button.sendActions(for: .touchUpInside)

        XCTAssertTrue(invoked)
    }

    func testInitWithAction_keepsAction() {
        var invoked = false
        let button = BlockButton(action: { _ in invoked = true })

        button.sendActions(for: .touchUpInside)

        XCTAssertTrue(invoked)
    }

    func testInitWithFrame_setsFrame() {
        let button = BlockButton(frame: CGRect(x: 5, y: 5, width: 20, height: 20))
        XCTAssertEqual(button.frame, CGRect(x: 5, y: 5, width: 20, height: 20))
    }

    func testInitWithFrameAndAction_firesAction() {
        var received: BlockButton?
        let button = BlockButton(frame: .zero) { received = $0 }

        button.sendActions(for: .touchUpInside)

        XCTAssertTrue(received === button)
    }

    // MARK: - addAction(_:)

    func testAddAction_replacesExistingAction() {
        var firstInvoked = false
        var secondInvoked = false
        let button = BlockButton(action: { _ in firstInvoked = true })

        button.addAction { _ in secondInvoked = true }
        button.sendActions(for: .touchUpInside)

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

    func testTouchDownAndUp_togglesHighlightLayer() {
        let button = BlockButton(frame: CGRect(x: 0, y: 0, width: 50, height: 20))
        button.action = { _ in }

        button.sendActions(for: .touchDown)
        XCTAssertNotNil(button.highlightLayer)

        button.sendActions(for: .touchUpInside)
        XCTAssertNil(button.highlightLayer)
    }
}
