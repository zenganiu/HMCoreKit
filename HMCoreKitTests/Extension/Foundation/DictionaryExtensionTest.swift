//
//  DictionaryExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class DictionaryExtensionTest: XCTestCase {

    // MARK: - hm_random()

    func testRandom_returnsExistingValue() {
        let dict = ["a": 1, "b": 2]
        let value = dict.hm_random()
        XCTAssertNotNil(value)
        XCTAssertTrue(dict.values.contains(value!))
    }

    func testRandom_emptyDictionary_returnsNil() {
        let dict: [String: Int] = [:]
        XCTAssertNil(dict.hm_random())
    }

    // MARK: - hm_union

    func testUnion_mergesDictionaries() {
        let result = ["a": 1].hm_union(["b": 2], ["c": 3])
        XCTAssertEqual(result, ["a": 1, "b": 2, "c": 3])
    }

    func testUnion_duplicateKey_usesLaterValue() {
        let result = ["a": 1].hm_union(["a": 9])
        XCTAssertEqual(result["a"], 9)
    }

    func testUnion_emptyParameter_returnsSelf() {
        XCTAssertEqual(["a": 1].hm_union([:]), ["a": 1])
    }

    // MARK: - hm_has

    func testHas_existingKey() {
        XCTAssertTrue(["a": 1].hm_has("a"))
    }

    func testHas_missingKey() {
        XCTAssertFalse(["a": 1].hm_has("b"))
    }

    // MARK: - hm_toArray

    func testToArray_mapsEntries() {
        let result = ["a": 1, "b": 2].hm_toArray { key, value in "\(key)\(value)" }
        XCTAssertEqual(Set(result), ["a1", "b2"])
    }

    func testToArray_emptyDictionary() {
        let dict: [String: Int] = [:]
        XCTAssertTrue(dict.hm_toArray { _, _ in 0 }.isEmpty)
    }

    // MARK: - hm_filter

    func testFilter_keepsMatchingEntries() {
        let result = ["a": 1, "b": 2, "c": 3].hm_filter { _, value in value > 1 }
        XCTAssertEqual(result, ["b": 2, "c": 3])
    }

    func testFilter_nothingMatches_returnsEmpty() {
        let result = ["a": 1].hm_filter { _, value in value > 10 }
        XCTAssertTrue(result.isEmpty)
    }

    // MARK: - hm_difference

    func testDifference_removesSameKeyValuePairs() {
        let result = ["a": 1, "b": 2, "c": 3].hm_difference(["a": 1, "b": 2])
        XCTAssertEqual(result, ["c": 3])
    }

    func testDifference_sameKeyDifferentValue_keepsEntry() {
        let result = ["a": 1].hm_difference(["a": 2])
        XCTAssertEqual(result, ["a": 1])
    }

    func testDifference_multipleParameters() {
        let result = ["a": 1, "b": 2, "c": 3].hm_difference(["a": 1], ["c": 3])
        XCTAssertEqual(result, ["b": 2])
    }

    // MARK: - hm_append

    func testAppend_mergesAndOverrides() {
        let result = ["a": 1, "b": 2].hm_append(["b": 9, "c": 3])
        XCTAssertEqual(result, ["a": 1, "b": 9, "c": 3])
    }

    func testAppend_emptyDictionary_returnsSelf() {
        XCTAssertEqual(["a": 1].hm_append([:]), ["a": 1])
    }
}
