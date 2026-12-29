//
//  IntExtensionTest.swift
//  HMCoreKitTests
//
//  Created by huimin on 2021/1/26.
//  Copyright © 2021 huimin. All rights reserved.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class IntExtensionTest: XCTestCase {

    // MARK: - hm_degreesToRadians

    func testDegreesToRadians_180EqualsPi() {
        XCTAssertEqual(180.hm_degreesToRadians, Double.pi, accuracy: 0.000001)
    }

    func testDegreesToRadians_zero() {
        XCTAssertEqual(0.hm_degreesToRadians, 0, accuracy: 0.000001)
    }

    func testDegreesToRadians_negative() {
        XCTAssertEqual((-90).hm_degreesToRadians, -Double.pi / 2, accuracy: 0.000001)
    }

    // MARK: - hm_radiansToDegrees

    func testRadiansToDegrees_piEquals180() {
        // hm_radiansToDegrees 定义在 CGFloat 上：π 弧度 = 180 度
        XCTAssertEqual(CGFloat(Double.pi).hm_radiansToDegrees, 180, accuracy: 0.000001)
        XCTAssertEqual(CGFloat(-Double.pi / 2).hm_radiansToDegrees, -90, accuracy: 0.000001)
    }

    // MARK: - 数值转换

    func testUIntConversion() {
        XCTAssertEqual(8.hm_uInt, UInt(8))
    }

    func testDoubleConversion() {
        XCTAssertEqual(8.hm_double, 8, accuracy: 0.000001)
    }

    func testFloatConversion() {
        XCTAssertEqual(8.hm_float, Float(8))
    }

    func testCGFloatConversion() {
        XCTAssertEqual(8.hm_cgFloat, CGFloat(8))
    }

    // MARK: - hm_digits

    func testDigits_positive() {
        XCTAssertEqual(123.hm_digits, [1, 2, 3])
    }

    func testDigits_negative_ignoresSign() {
        XCTAssertEqual((-456).hm_digits, [4, 5, 6])
    }

    func testDigits_zero() {
        XCTAssertEqual(0.hm_digits, [0])
    }

    func testDigits_singleDigit() {
        XCTAssertEqual(7.hm_digits, [7])
    }

    // MARK: - hm_digitsCount

    func testDigitsCount_zero() {
        XCTAssertEqual(0.hm_digitsCount, 1)
    }

    func testDigitsCount_singleDigit() {
        XCTAssertEqual(9.hm_digitsCount, 1)
    }

    func testDigitsCount_multipleDigits() {
        XCTAssertEqual(10.hm_digitsCount, 2)
        XCTAssertEqual(123.hm_digitsCount, 3)
        XCTAssertEqual(1000.hm_digitsCount, 4)
    }

    func testDigitsCount_negative_ignoresSign() {
        XCTAssertEqual((-456).hm_digitsCount, 3)
    }

    // MARK: - 边界与安全转换

    func testDigits_intMin_doesNotCrash() {
        // Swift.abs(Int.min) 会溢出，实现必须用 magnitude
        XCTAssertEqual(Int.min.hm_digits, [9, 2, 2, 3, 3, 7, 2, 0, 3, 6, 8, 5, 4, 7, 7, 5, 8, 0, 8])
        XCTAssertEqual(Int.min.hm_digitsCount, 19)
    }

    func testUIntOrNil() {
        XCTAssertEqual(5.hm_uIntOrNil, 5)
        XCTAssertEqual(0.hm_uIntOrNil, 0)
        XCTAssertNil((-1).hm_uIntOrNil)
    }
}
