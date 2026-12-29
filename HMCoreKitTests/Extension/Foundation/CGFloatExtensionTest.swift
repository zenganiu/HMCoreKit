//
//  CGFloatExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class CGFloatExtensionTest: XCTestCase {

    // MARK: - hm_degreesToRadians

    func testDegreesToRadians_zero() {
        XCTAssertEqual(CGFloat(0).hm_degreesToRadians, 0, accuracy: 0.000001)
    }

    func testDegreesToRadians_180EqualsPi() {
        XCTAssertEqual(CGFloat(180).hm_degreesToRadians, .pi, accuracy: 0.000001)
    }

    func testDegreesToRadians_negative() {
        XCTAssertEqual(CGFloat(-90).hm_degreesToRadians, -.pi / 2, accuracy: 0.000001)
    }

    // MARK: - hm_radiansToDegrees

    func testRadiansToDegrees_piEquals180() {
        XCTAssertEqual(CGFloat.pi.hm_radiansToDegrees, 180, accuracy: 0.000001)
    }

    func testRadiansToDegrees_roundTrip() {
        let degree = CGFloat(37)
        XCTAssertEqual(degree.hm_degreesToRadians.hm_radiansToDegrees, degree, accuracy: 0.000001)
    }

    // MARK: - hm_abs

    func testAbs_negative() {
        XCTAssertEqual(CGFloat(-3.5).hm_abs, 3.5)
    }

    func testAbs_positive() {
        XCTAssertEqual(CGFloat(3.5).hm_abs, 3.5)
    }

    // MARK: - hm_ceil

    func testCeil_positive() {
        XCTAssertEqual(CGFloat(1.2).hm_ceil, 2)
    }

    func testCeil_integerKeepsValue() {
        XCTAssertEqual(CGFloat(3).hm_ceil, 3)
    }

    func testCeil_negative() {
        XCTAssertEqual(CGFloat(-1.8).hm_ceil, -1)
    }

    // MARK: - hm_floor

    func testFloor_positive() {
        XCTAssertEqual(CGFloat(1.8).hm_floor, 1)
    }

    func testFloor_negative() {
        XCTAssertEqual(CGFloat(-1.2).hm_floor, -2)
    }

    // MARK: - hm_isPositive / hm_isNegative

    func testIsPositive_positiveValue() {
        XCTAssertTrue(CGFloat(0.1).hm_isPositive)
        XCTAssertFalse(CGFloat(0.1).hm_isNegative)
    }

    func testIsPositive_negativeValue() {
        XCTAssertTrue(CGFloat(-0.1).hm_isNegative)
        XCTAssertFalse(CGFloat(-0.1).hm_isPositive)
    }

    func testIsPositive_zeroIsNeither() {
        XCTAssertFalse(CGFloat(0).hm_isPositive)
        XCTAssertFalse(CGFloat(0).hm_isNegative)
    }

    // MARK: - 数值转换

    func testNumericConversions() {
        let value = CGFloat(12.75)
        XCTAssertEqual(value.hm_int, 12)
        XCTAssertEqual(value.hm_float, 12.75)
        XCTAssertEqual(value.hm_double, 12.75, accuracy: 0.000001)
    }

    // MARK: - hm_random()

    func testRandom_inUnitRange() {
        let value = CGFloat.hm_random()
        XCTAssertGreaterThanOrEqual(value, 0)
        XCTAssertLessThanOrEqual(value, 1)
    }

    // MARK: - hm_random / 安全转换

    func testRandom_withinUnitInterval() {
        // 修复前实现恒约等于 0，这里验证确实能产生 (0,1) 内的随机值
        var hasNonZero = false
        for _ in 0 ..< 100 {
            let value = CGFloat.hm_random()
            XCTAssertTrue(value >= 0 && value < 1)
            if value > 0 { hasNonZero = true }
        }
        XCTAssertTrue(hasNonZero)
    }

    func testIntOrNil() {
        XCTAssertEqual(CGFloat(2.9).hm_intOrNil, 2)
        XCTAssertNil(CGFloat.nan.hm_intOrNil)
        XCTAssertNil(CGFloat.infinity.hm_intOrNil)
    }
}
