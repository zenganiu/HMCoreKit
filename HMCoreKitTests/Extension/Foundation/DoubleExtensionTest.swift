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

    // MARK: - 安全转换

    func testIntOrNil() {
        XCTAssertEqual(1.9.hm_intOrNil, 1)
        XCTAssertEqual((-1.9).hm_intOrNil, -1)
        XCTAssertNil(Double.nan.hm_intOrNil)
        XCTAssertNil(Double.infinity.hm_intOrNil)
        XCTAssertNil(1e30.hm_intOrNil)
    }

    func testUInt64OrNil() {
        XCTAssertEqual(42.9.hm_uint64OrNil, 42)
        XCTAssertEqual(0.0.hm_uint64OrNil, 0)
        XCTAssertNil((-1.0).hm_uint64OrNil)
        XCTAssertNil(Double.nan.hm_uint64OrNil)
        XCTAssertNil(Double.infinity.hm_uint64OrNil)
    }
}
