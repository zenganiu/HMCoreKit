//
//  BlockPinchTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class BlockPinchTest: XCTestCase {

    // MARK: - init(action:)

    func testInit_isPinchGesture() {
        XCTAssertTrue(BlockPinch(action: nil) is UIPinchGestureRecognizer)
    }

    // MARK: - didPinch(_:)

    func testDidPinch_invokesAction() {
        var received: UIPinchGestureRecognizer?
        let pinch = BlockPinch(action: { received = $0 })

        pinch.didPinch(pinch)

        XCTAssertTrue(received === pinch)
    }

    func testDidPinch_nilAction_doesNotCrash() {
        let pinch = BlockPinch(action: nil)
        pinch.didPinch(pinch)
    }

    // MARK: - init(target:action:)

    func testInitWithTargetAndAction_doesNotCrash() {
        XCTAssertNotNil(BlockPinch(target: nil, action: nil))
    }
}
