//
//  BlockPanTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class BlockPanTest: XCTestCase {

    // MARK: - init(action:)

    func testInit_setsNothingButWorks() {
        let pan = BlockPan(action: nil)
        XCTAssertTrue(pan is UIPanGestureRecognizer)
    }

    // MARK: - didPan(_:)

    func testDidPan_invokesAction() {
        var received: UIPanGestureRecognizer?
        let pan = BlockPan(action: { received = $0 })

        pan.didPan(pan)

        XCTAssertTrue(received === pan)
    }

    func testDidPan_calledTwice_invokesActionTwice() {
        var count = 0
        let pan = BlockPan(action: { _ in count += 1 })

        pan.didPan(pan)
        pan.didPan(pan)

        XCTAssertEqual(count, 2)
    }

    func testDidPan_nilAction_doesNotCrash() {
        let pan = BlockPan(action: nil)
        pan.didPan(pan)
    }

    // MARK: - init(target:action:)

    func testInitWithTargetAndAction_doesNotCrash() {
        XCTAssertNotNil(BlockPan(target: nil, action: nil))
    }
}
