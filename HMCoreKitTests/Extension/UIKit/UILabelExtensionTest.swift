//
//  UILabelExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UILabelExtensionTest: XCTestCase {

    // MARK: - init(text:font:color:alignment:)

    func testInitWithAllParameters() {
        let font = UIFont.systemFont(ofSize: 20)
        let label = UILabel(text: "hello", font: font, color: .red, alignment: .center)

        XCTAssertEqual(label.text, "hello")
        XCTAssertEqual(label.font, font)
        XCTAssertEqual(label.textColor, .red)
        XCTAssertEqual(label.textAlignment, .center)
    }

    func testInitWithAllParameters_nilText() {
        let label = UILabel(text: nil, font: .systemFont(ofSize: 12), color: .blue, alignment: .left)
        XCTAssertNil(label.text)
        XCTAssertEqual(label.textColor, .blue)
    }

    // MARK: - init(text:)

    func testInitWithText() {
        let label = UILabel(text: "abc")
        XCTAssertEqual(label.text, "abc")
    }

    func testInitWithNilText() {
        XCTAssertNil(UILabel(text: nil).text)
    }

    // MARK: - init(text:style:)

    func testInitWithTextAndStyle_appliesPreferredFont() {
        let label = UILabel(text: "abc", style: .headline)
        XCTAssertEqual(label.text, "abc")
        XCTAssertEqual(label.font, UIFont.preferredFont(forTextStyle: .headline))
    }

    // MARK: - hm_getEstimatedSize(_:height:)

    func testGetEstimatedSize_defaultIsPositive() {
        let label = UILabel(text: "hello world")
        label.font = .systemFont(ofSize: 17)
        let size = label.hm_getEstimatedSize()
        XCTAssertGreaterThan(size.width, 0)
        XCTAssertGreaterThan(size.height, 0)
    }

    func testGetEstimatedSize_limitedWidth() {
        let label = UILabel(text: String(repeating: "hello ", count: 40))
        label.font = .systemFont(ofSize: 17)
        // 默认 numberOfLines = 1 时 sizeThatFits 不会换行，宽度限制不生效；多行才能验证收窄逻辑
        label.numberOfLines = 0
        let narrow = label.hm_getEstimatedSize(100, height: 10_000)
        let wide = label.hm_getEstimatedSize(10_000, height: 10_000)
        XCTAssertLessThanOrEqual(narrow.width, 100)
        XCTAssertGreaterThan(narrow.height, wide.height)
    }

    // MARK: - hm_getEstimatedHeight() / hm_getEstimatedWidth()

    func testGetEstimatedHeight_usesViewWidth() {
        let label = UILabel(text: String(repeating: "hello ", count: 40))
        label.font = .systemFont(ofSize: 17)
        label.frame = CGRect(x: 0, y: 0, width: 100, height: 20)

        let height = label.hm_getEstimatedHeight()

        XCTAssertGreaterThan(height, 0)
    }

    func testGetEstimatedWidth_isPositive() {
        let label = UILabel(text: "hello")
        label.font = .systemFont(ofSize: 17)
        XCTAssertGreaterThan(label.hm_getEstimatedWidth(), 0)
    }
}
