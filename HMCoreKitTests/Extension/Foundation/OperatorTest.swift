//
//  OperatorTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class OperatorTest: XCTestCase {

    // MARK: - 可选数组比较（HMCoreKit 自定义 == 已移除，以下为标准库行为）

    func testArrayEqual_bothValues() {
        let lhs: [Int]? = [1, 2]
        let rhs: [Int]? = [1, 2]
        XCTAssertEqual(lhs, rhs)
        XCTAssertTrue(lhs == rhs)
    }

    func testArrayEqual_bothNil() {
        let lhs: [Int]? = nil
        let rhs: [Int]? = nil
        XCTAssertTrue(lhs == rhs)
    }

    func testArrayEqual_oneNil_isNotEqual() {
        let lhs: [Int]? = [1]
        let rhs: [Int]? = nil
        XCTAssertFalse(lhs == rhs)
        XCTAssertFalse(rhs == lhs)
    }

    func testArrayEqual_differentContent_isNotEqual() {
        let lhs: [Int]? = [1]
        let rhs: [Int]? = [2]
        XCTAssertFalse(lhs == rhs)
    }

    // MARK: - 可选值比较（标准库行为）

    func testOptionalEqual_bothValues() {
        let lhs: String? = "a"
        let rhs: String? = "a"
        XCTAssertTrue(lhs == rhs)
    }

    func testOptionalEqual_bothNil() {
        let lhs: String? = nil
        let rhs: String? = nil
        XCTAssertTrue(lhs == rhs)
    }

    func testOptionalEqual_valueAndNil_isNotEqual() {
        let lhs: String? = "a"
        let rhs: String? = nil
        XCTAssertFalse(lhs == rhs)
    }

    func testOptionalEqual_differentValues_isNotEqual() {
        let lhs: String? = "a"
        let rhs: String? = "b"
        XCTAssertFalse(lhs == rhs)
    }

    // MARK: - NSAttributedString 相加

    func testAttributedStringPlus_concatenatesContent() {
        let left = NSAttributedString(string: "Hello")
        let right = NSAttributedString(string: "World")
        let result = left + right
        XCTAssertEqual(result.string, "HelloWorld")
    }

    func testAttributedStringPlus_keepsLeftAttributes() {
        let left = NSAttributedString(string: "Hello",
                                      attributes: [.foregroundColor: UIColor.red])
        let result = left + NSAttributedString(string: "World")
        let color = result.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor
        XCTAssertEqual(color, UIColor.red)
    }

    func testAttributedStringPlus_doesNotMutateLeft() {
        let left = NSAttributedString(string: "Hello")
        _ = left + NSAttributedString(string: "World")
        XCTAssertEqual(left.string, "Hello")
    }

    func testAttributedStringPlusEquals_appendsInPlace() {
        var left = NSAttributedString(string: "Hello")
        left += NSAttributedString(string: "World")
        XCTAssertEqual(left.string, "HelloWorld")
    }

    func testAttributedStringPlusEquals_withEmptyRight() {
        var left = NSAttributedString(string: "Hello")
        left += NSAttributedString(string: "")
        XCTAssertEqual(left.string, "Hello")
    }
}
