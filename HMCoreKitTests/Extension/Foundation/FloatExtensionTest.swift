//
//  FloatExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class FloatExtensionTest: XCTestCase {

    // MARK: - hm_int

    func testHmInt_truncatesFraction() {
        XCTAssertEqual(Float(12.9).hm_int, 12)
    }

    func testHmInt_negative() {
        XCTAssertEqual(Float(-12.9).hm_int, -12)
    }

    // MARK: - hm_double

    func testHmDouble() {
        XCTAssertEqual(Float(1.5).hm_double, 1.5, accuracy: 0.000001)
    }

    // MARK: - hm_cgFloat

    func testHmCGFloat() {
        XCTAssertEqual(Float(2.5).hm_cgFloat, CGFloat(2.5))
    }

    // MARK: - 安全转换

    func testIntOrNil() {
        XCTAssertEqual(Float(3.9).hm_intOrNil, 3)
        XCTAssertNil(Float.nan.hm_intOrNil)
        XCTAssertNil(Float.infinity.hm_intOrNil)
        XCTAssertNil(Float(1e30).hm_intOrNil)
    }
}
