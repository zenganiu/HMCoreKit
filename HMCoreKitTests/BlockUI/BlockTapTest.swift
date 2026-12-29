//
//  BlockTapTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class BlockTapTest: XCTestCase {

    // MARK: - init(tapCount:fingerCount:action:)

    func testInit_setsTapAndFingerCount() {
        let tap = BlockTap(tapCount: 2, fingerCount: 3, action: nil)
        XCTAssertEqual(tap.numberOfTapsRequired, 2)
        XCTAssertEqual(tap.numberOfTouchesRequired, 3)
    }

    func testInit_defaultsAreOne() {
        let tap = BlockTap(action: nil)
        XCTAssertEqual(tap.numberOfTapsRequired, 1)
        XCTAssertEqual(tap.numberOfTouchesRequired, 1)
    }

    // MARK: - didTap(_:)

    func testDidTap_invokesAction() {
        var received: UITapGestureRecognizer?
        let tap = BlockTap(tapCount: 1, fingerCount: 1, action: { received = $0 })

        tap.didTap(tap)

        XCTAssertTrue(received === tap)
    }

    func testDidTap_nilAction_doesNotCrash() {
        let tap = BlockTap(action: nil)
        tap.didTap(tap)
    }

    // MARK: - init(target:action:)

    func testInitWithTargetAndAction_doesNotCrash() {
        let tap = BlockTap(target: nil, action: nil)
        XCTAssertEqual(tap.numberOfTapsRequired, 1)
    }
}
