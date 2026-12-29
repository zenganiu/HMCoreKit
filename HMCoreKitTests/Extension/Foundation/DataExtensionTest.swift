//
//  DataExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class DataExtensionTest: XCTestCase {

    private let source = Data([0, 1, 2, 3, 4, 5])

    // MARK: - hm_subData(start:length:)

    func testSubData_normalRange() {
        XCTAssertEqual(source.hm_subData(start: 1, length: 3), Data([1, 2, 3]))
    }

    func testSubData_lengthExceedsEnd_truncatesToEnd() {
        XCTAssertEqual(source.hm_subData(start: 4, length: 10), Data([4, 5]))
    }

    func testSubData_negativeStart_returnsEmpty() {
        XCTAssertEqual(source.hm_subData(start: -1, length: 2), Data())
    }

    func testSubData_zeroOrNegativeLength_returnsEmpty() {
        XCTAssertEqual(source.hm_subData(start: 0, length: 0), Data())
        XCTAssertEqual(source.hm_subData(start: 0, length: -5), Data())
    }

    func testSubData_startEqualsCount_returnsEmpty() {
        XCTAssertEqual(source.hm_subData(start: 6, length: 2), Data())
    }

    // MARK: - hm_toString(encoding:)

    func testToString_utf8() {
        let data = Data("hello 中文".utf8)
        XCTAssertEqual(data.hm_toString(), "hello 中文")
    }

    func testToString_asciiEncoding() {
        XCTAssertEqual(Data([65, 66, 67]).hm_toString(encoding: .ascii), "ABC")
    }

    func testToString_invalidEncoding_returnsNil() {
        // 0xFF 不是合法的 UTF-8 起始字节
        XCTAssertNil(Data([0xFF]).hm_toString())
    }

    // MARK: - hm_jsonObject(options:)

    func testJsonObject_dictionary() throws {
        let data = Data(#"{"name":"hm","age":18}"#.utf8)
        let object = try data.hm_jsonObject()
        let dict = try XCTUnwrap(object as? [String: Any])
        XCTAssertEqual(dict["name"] as? String, "hm")
        XCTAssertEqual(dict["age"] as? Int, 18)
    }

    func testJsonObject_array() throws {
        let data = Data("[1,2,3]".utf8)
        let object = try data.hm_jsonObject()
        XCTAssertEqual(object as? [Int], [1, 2, 3])
    }

    func testJsonObject_invalidData_throws() {
        XCTAssertThrowsError(try Data("not json".utf8).hm_jsonObject())
    }
}
