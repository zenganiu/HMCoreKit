//
//  UIEdgeInsetsExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIEdgeInsetsExtensionTest: XCTestCase {

    // MARK: - init(all:)

    func testInitAll_setsSameValueOnEveryEdge() {
        let insets = UIEdgeInsets(all: 8)
        XCTAssertEqual(insets, UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
    }

    func testInitAll_zero() {
        XCTAssertEqual(UIEdgeInsets(all: 0), .zero)
    }

    func testInitAll_negative() {
        let insets = UIEdgeInsets(all: -4)
        XCTAssertEqual(insets.top, -4)
        XCTAssertEqual(insets.left, -4)
        XCTAssertEqual(insets.bottom, -4)
        XCTAssertEqual(insets.right, -4)
    }
}
