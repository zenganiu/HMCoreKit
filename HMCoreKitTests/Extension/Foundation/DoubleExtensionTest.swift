//
//  DoubleExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class DoubleExtensionTest: XCTestCase {

    // MARK: - hm_int

    func testHmInt_truncatesFraction() {
        XCTAssertEqual(Double(12.9).hm_int, 12)
    }

    func testHmInt_negative() {
        XCTAssertEqual(Double(-12.9).hm_int, -12)
    }

    // MARK: - hm_float

    func testHmFloat() {
        XCTAssertEqual(Double(1.5).hm_float, 1.5)
    }

    // MARK: - hm_uint64

    func testHmUint64() {
        XCTAssertEqual(Double(42).hm_uint64, 42)
    }

    // MARK: - hm_cgFloat

    func testHmCGFloat() {
        XCTAssertEqual(Double(3.25).hm_cgFloat, CGFloat(3.25))
    }
}
