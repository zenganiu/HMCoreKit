//
//  ArrayExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class ArrayExtensionTest: XCTestCase {

    // MARK: - hm_safeGet(count:)

    func testSafeGetCount_normal() {
        XCTAssertEqual([1, 2, 3, 4].hm_safeGet(count: 2), [1, 2])
    }

    func testSafeGetCount_zeroOrNegative_returnsEmpty() {
        XCTAssertEqual([1, 2, 3].hm_safeGet(count: 0), [])
        XCTAssertEqual([1, 2, 3].hm_safeGet(count: -1), [])
    }

    func testSafeGetCount_largerThanCount_returnsAll() {
        XCTAssertEqual([1, 2, 3].hm_safeGet(count: 10), [1, 2, 3])
    }

    func testSafeGetCount_emptyArray() {
        let empty: [Int] = []
        XCTAssertEqual(empty.hm_safeGet(count: 3), [])
    }

    // MARK: - hm_safeGet(at:)

    func testSafeGetAtIndex_valid() {
        XCTAssertEqual(["a", "b"].hm_safeGet(at: 1), "b")
    }

    func testSafeGetAtIndex_outOfBounds_returnsNil() {
        XCTAssertNil(["a", "b"].hm_safeGet(at: 2))
        XCTAssertNil(["a", "b"].hm_safeGet(at: -1))
        XCTAssertNil([Int]().hm_safeGet(at: 0))
    }

    // MARK: - hm_safeRemove(at:)

    func testSafeRemove_valid_removesAndReturnsElement() {
        var array = [1, 2, 3]
        let removed = array.hm_safeRemove(at: 1)
        XCTAssertEqual(removed, 2)
        XCTAssertEqual(array, [1, 3])
    }

    func testSafeRemove_invalidIndex_returnsNilAndKeepsArray() {
        var array = [1, 2, 3]
        XCTAssertNil(array.hm_safeRemove(at: 3))
        XCTAssertNil(array.hm_safeRemove(at: -1))
        XCTAssertEqual(array, [1, 2, 3])
    }

    // MARK: - hm_random()

    func testRandom_nonEmptyArray_returnsContainedElement() {
        let array = ["x", "y", "z"]
        let value = array.hm_random()
        XCTAssertNotNil(value)
        XCTAssertTrue(array.contains(value!))
    }

    func testRandom_emptyArray_returnsNil() {
        let empty: [String] = []
        XCTAssertNil(empty.hm_random())
    }

    // MARK: - hm_difference

    func testDifference_removesElementsInOtherArrays() {
        let a = [1, 2, 3]
        let b = [2, 3]
        XCTAssertEqual(a.hm_difference(b), [1])
    }

    func testDifference_multipleParameters() {
        XCTAssertEqual([1, 2, 3, 4].hm_difference([1], [4]), [2, 3])
    }

    func testDifference_noOverlap_returnsSelf() {
        XCTAssertEqual(["a", "b"].hm_difference(["c"]), ["a", "b"])
    }

    // MARK: - hm_union

    func testUnion_mergesAndRemovesDuplicates() {
        XCTAssertEqual([1, 2, 3].hm_union([3, 4]), [1, 2, 3, 4])
    }

    func testUnion_multipleParameters() {
        XCTAssertEqual([1].hm_union([2], [1, 3]), [1, 2, 3])
    }

    func testUnion_emptyParameter_returnsSelf() {
        XCTAssertEqual([1, 2].hm_union([Int]()), [1, 2])
    }

    // MARK: - hm_unique

    func testUnique_removesDuplicatesKeepingOrder() {
        XCTAssertEqual([1, 2, 2, 3, 3, 1].hm_unique(), [1, 2, 3])
    }

    func testUnique_emptyArray() {
        XCTAssertEqual([Int]().hm_unique(), [])
    }

    // MARK: - hm_after(item:)

    func testAfter_itemExists_returnsNextElement() {
        XCTAssertEqual(["a", "b", "c"].hm_after(item: "a"), "b")
    }

    func testAfter_itemIsLast_returnsNil() {
        XCTAssertNil(["a", "b"].hm_after(item: "b"))
    }

    func testAfter_itemNotExists_returnsNil() {
        XCTAssertNil(["a", "b"].hm_after(item: "z"))
    }
}
