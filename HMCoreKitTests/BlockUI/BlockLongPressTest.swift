//
//  BlockLongPressTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class BlockLongPressTest: XCTestCase {

    // MARK: - init(action:)

    func testInit_setsMinimumPressDurationToTwoSeconds() {
        let longPress = BlockLongPress(action: nil)
        XCTAssertEqual(longPress.minimumPressDuration, 2)
    }

    // MARK: - didLongPressed(_:)

    func testDidLongPressed_onlyBeganStateTriggersAction() {
        var invoked = false
        let longPress = BlockLongPress(action: { _ in invoked = true })

        // 手势未开始（state == .possible）时不回调
        longPress.didLongPressed(longPress)
        XCTAssertFalse(invoked)
    }

    func testDidLongPressed_nilAction_doesNotCrash() {
        let longPress = BlockLongPress(action: nil)
        longPress.didLongPressed(longPress)
    }

    // MARK: - init(target:action:)

    func testInitWithTargetAndAction_doesNotCrash() {
        XCTAssertNotNil(BlockLongPress(target: nil, action: nil))
    }
}
