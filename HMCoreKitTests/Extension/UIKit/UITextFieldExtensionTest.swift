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

    /// 无宿主单元测试中 sendActions(for:) 不分发事件，直接调用 @objc 的 tfDidChange 验证截断逻辑。
    /// 注意：@objc fileprivate 方法的 selector 会被编译器补全参数名，实际为 tfDidChangeWithTextField:，
    /// 与源码中 #selector(tfDidChange) 生成的一致。
    private func triggerEditingChanged(_ textField: UITextField) {
        _ = textField.perform(NSSelectorFromString("tfDidChangeWithTextField:"), with: textField)
    }

    // MARK: - hm_limitLength(length:)

    func testLimitLength_doesNotOccupyTag() {
        let textField = UITextField()
        textField.tag = 42
        textField.hm_limitLength(length: 5)
        // 长度存关联对象，不占用业务方 tag
        XCTAssertEqual(textField.tag, 42)
    }

    func testLimitLength_repeatedCalls_usesLatestLength() {
        let textField = UITextField()
        textField.hm_limitLength(length: 10)
        textField.hm_limitLength(length: 3)
        textField.text = "123456"

        triggerEditingChanged(textField)

        XCTAssertEqual(textField.text, "123")
    }

    func testLimitLength_typingOverLimit_truncatesText() {
        let textField = UITextField()
        textField.hm_limitLength(length: 5)
        textField.text = "1234567890"

        triggerEditingChanged(textField)

        XCTAssertEqual(textField.text, "12345")
    }

    func testLimitLength_typingWithinLimit_keepsText() {
        let textField = UITextField()
        textField.hm_limitLength(length: 5)
        textField.text = "123"

        triggerEditingChanged(textField)

        XCTAssertEqual(textField.text, "123")
    }

    func testLimitLength_nilText_doesNotCrash() {
        let textField = UITextField()
        textField.hm_limitLength(length: 3)
        textField.text = nil

        triggerEditingChanged(textField)

        // UITextField.text 会把 nil 归一化为空字符串，这里验证调用安全且文本仍为空
        XCTAssertTrue(textField.text?.isEmpty ?? true)
    }

    func testLimitLength_exactLength_keepsText() {
        let textField = UITextField()
        textField.hm_limitLength(length: 4)
        textField.text = "abcd"

        triggerEditingChanged(textField)

        XCTAssertEqual(textField.text, "abcd")
    }
}
