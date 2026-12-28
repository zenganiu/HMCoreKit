//
//  StringExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
@testable import HMCoreKit

final class StringExtensionTest: XCTestCase {

    // MARK: - hm_findForRegexAndReplace

    func testFindForRegexAndReplace_validPattern() {
        XCTAssertEqual("a1b2c3".hm_findForRegexAndReplace(pattern: "\\d", with: "#"), "a#b#c#")
    }

    func testFindForRegexAndReplace_emptyReplacement() {
        XCTAssertEqual("a-1-b-2".hm_findForRegexAndReplace(pattern: "\\d-?", with: ""), "a-b-")
    }

    func testFindForRegexAndReplace_invalidPattern_keepsOriginalString() {
        let original = "abc123"
        XCTAssertEqual(original.hm_findForRegexAndReplace(pattern: "[", with: "X"), original)
    }

    func testFindForRegexAndReplace_invalidPattern_doesNotReturnReplacementTemplate() {
        let original = "hello"
        let result = original.hm_findForRegexAndReplace(pattern: "(", with: "REPLACED")
        XCTAssertNotEqual(result, "REPLACED")
        XCTAssertEqual(result, original)
    }

    func testFindForRegexAndReplace_regexMetacharactersInReplacement() {
        // 替换模板中的 $1 应正常生效
        let result = "2026-12-28".hm_findForRegexAndReplace(pattern: "(\\d{4})-(\\d{2})-(\\d{2})", with: "$1/$2/$3")
        XCTAssertEqual(result, "2026/12/28")
    }
}