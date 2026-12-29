//
//  BoolExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class BoolExtensionTest: XCTestCase {

    // MARK: - hm_int

    func testHmInt_trueIsOne() {
        XCTAssertEqual(true.hm_int, 1)
    }

    func testHmInt_falseIsZero() {
        XCTAssertEqual(false.hm_int, 0)
    }

    // MARK: - hm_string

    func testHmString_true() {
        XCTAssertEqual(true.hm_string, "true")
    }

    func testHmString_false() {
        XCTAssertEqual(false.hm_string, "false")
    }
}
