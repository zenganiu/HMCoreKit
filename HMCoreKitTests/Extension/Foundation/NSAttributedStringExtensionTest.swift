//
//  NSAttributedStringExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class NSAttributedStringExtensionTest: XCTestCase {

    // MARK: - hm_addAttribute(ranges:font:textColor:)

    func testAddAttributeWithFontOnly_doesNotWriteNilTextColor() {
        let attributed = NSAttributedString(string: "Hello World")
        let font = UIFont.systemFont(ofSize: 15)

        let result = attributed.hm_addAttribute(ranges: [NSRange(location: 0, length: 5)],
                                                font: font,
                                                textColor: nil)

        var effectiveRange = NSRange(location: 0, length: 0)
        let resultFont = result.attribute(.font, at: 0, effectiveRange: &effectiveRange) as? UIFont
        XCTAssertEqual(resultFont, font)
        XCTAssertEqual(effectiveRange, NSRange(location: 0, length: 5))
        XCTAssertNil(result.attribute(.foregroundColor, at: 0, effectiveRange: nil))
    }

    func testAddAttributeWithTextColorOnly_doesNotWriteNilFont() {
        let attributed = NSAttributedString(string: "Hello World")
        let color = UIColor.red

        let result = attributed.hm_addAttribute(ranges: [NSRange(location: 6, length: 5)],
                                                font: nil,
                                                textColor: color)

        let resultColor = result.attribute(.foregroundColor, at: 6, effectiveRange: nil) as? UIColor
        XCTAssertTrue(resultColor?.isEqual(color) == true)
        XCTAssertNil(result.attribute(.font, at: 6, effectiveRange: nil))
        // 未指定的前半段不应有颜色属性
        XCTAssertNil(result.attribute(.foregroundColor, at: 0, effectiveRange: nil))
    }

    func testAddAttributeWithBothNil_returnsUnchanged() {
        let attributed = NSAttributedString(string: "abc")

        let result = attributed.hm_addAttribute(ranges: [NSRange(location: 0, length: 3)])

        XCTAssertEqual(result.string, "abc")
        XCTAssertNil(result.attribute(.font, at: 0, effectiveRange: nil))
        XCTAssertNil(result.attribute(.foregroundColor, at: 0, effectiveRange: nil))
    }

    func testAddAttributeWithMultipleRanges_appliesToAllRanges() {
        let attributed = NSAttributedString(string: "12345678")
        let font = UIFont.systemFont(ofSize: 20)

        let result = attributed.hm_addAttribute(ranges: [NSRange(location: 0, length: 2),
                                                        NSRange(location: 4, length: 2)],
                                                font: font,
                                                textColor: .blue)

        XCTAssertEqual(result.attribute(.font, at: 0, effectiveRange: nil) as? UIFont, font)
        XCTAssertEqual(result.attribute(.font, at: 1, effectiveRange: nil) as? UIFont, font)
        XCTAssertNil(result.attribute(.font, at: 2, effectiveRange: nil))
        XCTAssertEqual(result.attribute(.font, at: 4, effectiveRange: nil) as? UIFont, font)
        XCTAssertNil(result.attribute(.font, at: 6, effectiveRange: nil))
        let color = result.attribute(.foregroundColor, at: 5, effectiveRange: nil) as? UIColor
        XCTAssertTrue(color?.isEqual(UIColor.blue) == true)
    }

    // MARK: - hm_addAttribute(regex:font:textColor:)

    func testAddAttributeByRegex_textColorOnly() {
        let attributed = NSAttributedString(string: "价格 100 元")
        let digitsRange = NSRange(location: 3, length: 3)

        let result = attributed.hm_addAttribute(regex: "\\d+", textColor: .red)

        let range = NSRange(location: digitsRange.location, length: digitsRange.length)
        let color = result.attribute(.foregroundColor, at: range.location, effectiveRange: nil) as? UIColor
        XCTAssertTrue(color?.isEqual(UIColor.red) == true)
        XCTAssertNil(result.attribute(.font, at: range.location, effectiveRange: nil))
        XCTAssertNil(result.attribute(.foregroundColor, at: 0, effectiveRange: nil))
    }

    func testAddAttributeByRegex_fontOnly() {
        let attributed = NSAttributedString(string: "abc123def")
        let font = UIFont.boldSystemFont(ofSize: 18)

        let result = attributed.hm_addAttribute(regex: "\\d+", font: font, textColor: nil)

        XCTAssertEqual(result.attribute(.font, at: 3, effectiveRange: nil) as? UIFont, font)
        XCTAssertNil(result.attribute(.font, at: 0, effectiveRange: nil))
        XCTAssertNil(result.attribute(.foregroundColor, at: 3, effectiveRange: nil))
    }

    func testAddAttributeByRegex_bothNil_returnsUnchanged() {
        let attributed = NSAttributedString(string: "abc123")

        let result = attributed.hm_addAttribute(regex: "\\d+")

        XCTAssertEqual(result.string, "abc123")
        XCTAssertNil(result.attribute(.font, at: 3, effectiveRange: nil))
        XCTAssertNil(result.attribute(.foregroundColor, at: 3, effectiveRange: nil))
    }

    // MARK: - 其它便捷方法

    func testUnderline_appliesToFullString() {
        let attributed = NSAttributedString(string: "abcdef")

        let result = attributed.hm_underline()

        let underline = result.attribute(.underlineStyle, at: 0, effectiveRange: nil) as? Int
        XCTAssertEqual(underline, NSUnderlineStyle.single.rawValue)
        let endUnderline = result.attribute(.underlineStyle, at: 5, effectiveRange: nil) as? Int
        XCTAssertEqual(endUnderline, NSUnderlineStyle.single.rawValue)
    }

    func testStrikethrough_appliesToFullString() {
        let attributed = NSAttributedString(string: "abcdef")

        let result = attributed.hm_strikethrough()

        let style = result.attribute(.strikethroughStyle, at: 5, effectiveRange: nil) as? Int
        XCTAssertEqual(style, NSUnderlineStyle.single.rawValue)
    }

    func testColor_appliesToFullString() {
        let attributed = NSAttributedString(string: "abcdef")

        let result = attributed.hm_color(.green)

        let color = result.attribute(.foregroundColor, at: 5, effectiveRange: nil) as? UIColor
        XCTAssertTrue(color?.isEqual(UIColor.green) == true)
    }

    // MARK: - init(string:font:textColor:)

    func testConvenienceInit_setsFontAndColor() {
        let font = UIFont.systemFont(ofSize: 21)
        let attributed = NSAttributedString(string: "abc", font: font, textColor: .red)

        XCTAssertEqual(attributed.string, "abc")
        XCTAssertEqual(attributed.attribute(.font, at: 0, effectiveRange: nil) as? UIFont, font)
        XCTAssertEqual(attributed.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .red)
    }

    func testConvenienceInit_defaultsAreSystemFontAndBlack() {
        // 注意：NSAttributedString(string:) 会命中系统无属性初始化器而不是本库的便利初始化器，
        // 验证默认值必须显式带上 font: 或 textColor: 标签
        let withDefaultColor = NSAttributedString(string: "abc", font: .systemFont(ofSize: 17))
        XCTAssertEqual(withDefaultColor.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .black)

        let withDefaultFont = NSAttributedString(string: "abc", textColor: .black)
        XCTAssertEqual(withDefaultFont.attribute(.font, at: 0, effectiveRange: nil) as? UIFont,
                       UIFont.systemFont(ofSize: 17))
    }

    // MARK: - hm_height(maxWidth:) / hm_width(maxHeight:)

    func testHeight_singleLineIsPositive() {
        XCTAssertGreaterThan(NSAttributedString(string: "hello").hm_height(maxWidth: 300), 0)
    }

    func testHeight_wrappedIsTallerThanSingleLine() {
        let single = NSAttributedString(string: "hello").hm_height(maxWidth: 300)
        let wrapped = NSAttributedString(string: String(repeating: "hello ", count: 40)).hm_height(maxWidth: 100)
        XCTAssertGreaterThan(wrapped, single)
    }

    func testWidth_isPositive() {
        XCTAssertGreaterThan(NSAttributedString(string: "hello").hm_width(maxHeight: 100), 0)
    }

    // MARK: - hm_italic

    func testItalic_keepsFontSizeAndAddsItalicTrait() {
        let font = UIFont.systemFont(ofSize: 18)
        let attributed = NSAttributedString(string: "abc", font: font, textColor: .black)

        let result = attributed.hm_italic()

        let resultFont = try? XCTUnwrap(result.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)
        XCTAssertEqual(resultFont?.pointSize, 18)
        XCTAssertTrue(resultFont?.fontDescriptor.symbolicTraits.contains(.traitItalic) == true)
    }

    func testItalic_doesNotMutateOriginal() {
        let original = NSAttributedString(string: "abc", font: .systemFont(ofSize: 18), textColor: .black)

        _ = original.hm_italic()

        let font = original.attribute(.font, at: 0, effectiveRange: nil) as? UIFont
        XCTAssertFalse(font?.fontDescriptor.symbolicTraits.contains(.traitItalic) == true)
    }

    func testItalic_onEmptyString_doesNotCrash() {
        let result = NSAttributedString(string: "").hm_italic()
        XCTAssertEqual(result.string, "")
    }

    // MARK: - hm_addAttribute(ranges:attributes:)

    func testAddAttributeWithAttributesDictionary_appliesToAllRanges() {
        let attributed = NSAttributedString(string: "abcdef")

        let result = attributed.hm_addAttribute(ranges: [NSRange(location: 0, length: 2),
                                                         NSRange(location: 4, length: 2)],
                                               attributes: [.foregroundColor: UIColor.red])

        XCTAssertEqual(result.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor, .red)
        XCTAssertEqual(result.attribute(.foregroundColor, at: 1, effectiveRange: nil) as? UIColor, .red)
        XCTAssertNil(result.attribute(.foregroundColor, at: 2, effectiveRange: nil))
        XCTAssertEqual(result.attribute(.foregroundColor, at: 4, effectiveRange: nil) as? UIColor, .red)
    }

    func testAddAttributeWithAttributesDictionary_emptyRanges_returnsCopy() {
        let attributed = NSAttributedString(string: "abc")

        let result = attributed.hm_addAttribute(ranges: [], attributes: [.foregroundColor: UIColor.red])

        XCTAssertEqual(result.string, "abc")
        XCTAssertNil(result.attribute(.foregroundColor, at: 0, effectiveRange: nil))
    }

    // MARK: - hm_addAttribute(regex:attributes:)

    func testAddAttributeWithRegexAndAttributes_appliesToMatches() {
        let attributed = NSAttributedString(string: "a1b22")

        let result = attributed.hm_addAttribute(regex: "\\d+",
                                                attributes: [.foregroundColor: UIColor.blue])

        XCTAssertNil(result.attribute(.foregroundColor, at: 0, effectiveRange: nil))
        XCTAssertEqual(result.attribute(.foregroundColor, at: 1, effectiveRange: nil) as? UIColor, .blue)
        XCTAssertEqual(result.attribute(.foregroundColor, at: 3, effectiveRange: nil) as? UIColor, .blue)
    }

    func testAddAttributeWithRegexAndAttributes_noMatch_returnsUnchanged() {
        let attributed = NSAttributedString(string: "abc")

        let result = attributed.hm_addAttribute(regex: "\\d", attributes: [.foregroundColor: UIColor.blue])

        XCTAssertNil(result.attribute(.foregroundColor, at: 0, effectiveRange: nil))
    }

    // MARK: - 越界 range 防御

    func testAddAttribute_outOfBoundsRange_isIgnored() {
        let text = NSAttributedString(string: "abc")
        let result = text.hm_addAttribute(
            ranges: [NSRange(location: 100, length: 5), NSRange(location: 0, length: 1)],
            attributes: [.foregroundColor: UIColor.red])

        // 越界 range 被跳过，合法 range 正常生效，不抛异常
        let color = result.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor
        XCTAssertEqual(color, UIColor.red)
        XCTAssertEqual(result.string, "abc")
    }
}