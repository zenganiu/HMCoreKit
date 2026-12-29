//
//  BlockSwipeTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class BlockSwipeTest: XCTestCase {

    // MARK: - init(direction:fingerCount:action:)

    func testInit_setsDirectionAndTouches() {
        let swipe = BlockSwipe(direction: .left, fingerCount: 2, action: nil)
        XCTAssertEqual(swipe.direction, .left)
        XCTAssertEqual(swipe.numberOfTouchesRequired, 2)
    }

    func testInit_defaultFingerCountIsOne() {
        let swipe = BlockSwipe(direction: .right, action: nil)
        XCTAssertEqual(swipe.direction, .right)
        XCTAssertEqual(swipe.numberOfTouchesRequired, 1)
    }

    // MARK: - didSwipe(_:)

    func testDidSwipe_invokesAction() {
        var received: UISwipeGestureRecognizer?
        let swipe = BlockSwipe(direction: .up, action: { received = $0 })

        swipe.didSwipe(swipe)

        XCTAssertTrue(received === swipe)
    }

    func testDidSwipe_nilAction_doesNotCrash() {
        let swipe = BlockSwipe(direction: .down, action: nil)
        swipe.didSwipe(swipe)
    }

    // MARK: - init(target:action:)

    func testInitWithTarget_doesNotCrash() {
        let swipe = BlockSwipe(target: nil, action: nil)
        XCTAssertEqual(swipe.numberOfTouchesRequired, 1)
    }
}
