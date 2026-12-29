//
//  UITextFieldExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UITextFieldExtensionTest: XCTestCase {

    // MARK: - hm_limitLength(length:)

    func testLimitLength_storesLengthInTag() {
        let textField = UITextField()
        textField.hm_limitLength(length: 5)
        XCTAssertEqual(textField.tag, 5)
    }

    func testLimitLength_typingOverLimit_truncatesText() {
        let textField = UITextField()
        textField.hm_limitLength(length: 5)
        textField.text = "1234567890"

        textField.sendActions(for: .editingChanged)

        XCTAssertEqual(textField.text, "12345")
    }

    func testLimitLength_typingWithinLimit_keepsText() {
        let textField = UITextField()
        textField.hm_limitLength(length: 5)
        textField.text = "123"

        textField.sendActions(for: .editingChanged)

        XCTAssertEqual(textField.text, "123")
    }

    func testLimitLength_nilText_doesNotCrash() {
        let textField = UITextField()
        textField.hm_limitLength(length: 3)
        textField.text = nil

        textField.sendActions(for: .editingChanged)

        XCTAssertNil(textField.text)
    }

    func testLimitLength_exactLength_keepsText() {
        let textField = UITextField()
        textField.hm_limitLength(length: 4)
        textField.text = "abcd"

        textField.sendActions(for: .editingChanged)

        XCTAssertEqual(textField.text, "abcd")
    }
}
