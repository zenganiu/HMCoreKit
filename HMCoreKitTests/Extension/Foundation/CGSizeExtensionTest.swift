//
//  CGSizeExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class CGSizeExtensionTest: XCTestCase {

    // MARK: - hm_aspectRatio

    func testAspectRatio_normal() {
        XCTAssertEqual(CGSize(width: 200, height: 100).hm_aspectRatio, 2, accuracy: 0.000001)
    }

    func testAspectRatio_zeroHeight_returnsZero() {
        XCTAssertEqual(CGSize(width: 200, height: 0).hm_aspectRatio, 0)
    }

    // MARK: - hm_maxDimension / hm_minDimension

    func testMaxDimension_returnsLargerValue() {
        XCTAssertEqual(CGSize(width: 30, height: 80).hm_maxDimension, 80)
    }

    func testMinDimension_returnsSmallerValue() {
        XCTAssertEqual(CGSize(width: 30, height: 80).hm_minDimension, 30)
    }

    func testMinAndMaxDimension_squareSize() {
        let size = CGSize(width: 50, height: 50)
        XCTAssertEqual(size.hm_maxDimension, 50)
        XCTAssertEqual(size.hm_minDimension, 50)
    }

    // MARK: - hm_aspectFit(to:)

    func testAspectFit_fitsInsideBoundingSize() {
        let result = CGSize(width: 120, height: 80).hm_aspectFit(to: CGSize(width: 100, height: 50))
        XCTAssertEqual(result.width, 75, accuracy: 0.000001)
        XCTAssertEqual(result.height, 50, accuracy: 0.000001)
    }

    func testAspectFit_alreadyFits_keepsSize() {
        let result = CGSize(width: 10, height: 10).hm_aspectFit(to: CGSize(width: 100, height: 100))
        XCTAssertEqual(result.width, 100, accuracy: 0.000001)
        XCTAssertEqual(result.height, 100, accuracy: 0.000001)
    }

    // MARK: - hm_aspectFill(to:)

    func testAspectFill_coversBoundingSize() {
        let result = CGSize(width: 20, height: 120).hm_aspectFill(to: CGSize(width: 100, height: 60))
        XCTAssertEqual(result.width, 100, accuracy: 0.000001)
        XCTAssertEqual(result.height, 600, accuracy: 0.000001)
    }

    func testAspectFitAndFill_keepAspectRatio() {
        let source = CGSize(width: 4, height: 3)
        let fitted = source.hm_aspectFit(to: CGSize(width: 40, height: 40))
        let filled = source.hm_aspectFill(to: CGSize(width: 40, height: 40))
        XCTAssertEqual(fitted.width / fitted.height, 4.0 / 3.0, accuracy: 0.000001)
        XCTAssertEqual(filled.width / filled.height, 4.0 / 3.0, accuracy: 0.000001)
        XCTAssertLessThanOrEqual(fitted.width, 40)
        XCTAssertGreaterThanOrEqual(filled.height, 40 - 0.000001)
    }

    // MARK: - hm_scale(scale:)

    func testScale_multipliesBothDimensions() {
        let result = CGSize(width: 10, height: 20).hm_scale(scale: 1.5)
        XCTAssertEqual(result.width, 15, accuracy: 0.000001)
        XCTAssertEqual(result.height, 30, accuracy: 0.000001)
    }

    func testScale_zero() {
        let result = CGSize(width: 10, height: 20).hm_scale(scale: 0)
        XCTAssertEqual(result, .zero)
    }

    // MARK: - 操作符

    func testPlusOperator() {
        let result = CGSize(width: 5, height: 10) + CGSize(width: 3, height: 4)
        XCTAssertEqual(result.width, 8)
        XCTAssertEqual(result.height, 14)
    }

    func testPlusEqualsOperator() {
        var size = CGSize(width: 5, height: 10)
        size += CGSize(width: 3, height: 4)
        XCTAssertEqual(size.width, 8)
        XCTAssertEqual(size.height, 14)
    }

    func testMinusOperator() {
        let result = CGSize(width: 5, height: 10) - CGSize(width: 3, height: 4)
        XCTAssertEqual(result.width, 2)
        XCTAssertEqual(result.height, 6)
    }

    func testMinusEqualsOperator() {
        var size = CGSize(width: 5, height: 10)
        size -= CGSize(width: 3, height: 4)
        XCTAssertEqual(size.width, 2)
        XCTAssertEqual(size.height, 6)
    }

    func testMultiplySizesOperator() {
        let result = CGSize(width: 5, height: 10) * CGSize(width: 3, height: 4)
        XCTAssertEqual(result.width, 15)
        XCTAssertEqual(result.height, 40)
    }

    func testMultiplyScalarRightOperator() {
        let result = CGSize(width: 5, height: 10) * 5
        XCTAssertEqual(result.width, 25)
        XCTAssertEqual(result.height, 50)
    }

    func testMultiplyScalarLeftOperator() {
        let result = 5 * CGSize(width: 5, height: 10)
        XCTAssertEqual(result.width, 25)
        XCTAssertEqual(result.height, 50)
    }

    func testMultiplyEqualsSizeOperator() {
        var size = CGSize(width: 5, height: 10)
        size *= CGSize(width: 3, height: 4)
        XCTAssertEqual(size.width, 15)
        XCTAssertEqual(size.height, 40)
    }

    func testMultiplyEqualsScalarOperator() {
        var size = CGSize(width: 5, height: 10)
        size *= 3
        XCTAssertEqual(size.width, 15)
        XCTAssertEqual(size.height, 30)
    }
}
