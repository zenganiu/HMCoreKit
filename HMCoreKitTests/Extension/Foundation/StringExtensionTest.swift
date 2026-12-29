//
//  StringExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class StringExtensionTest: XCTestCase {

    // MARK: - hm_base64Decoded / hm_base64Encoded

    func testBase64Encoded_andDecoded_roundTrip() {
        XCTAssertEqual("hello".hm_base64Encoded, "aGVsbG8=")
        XCTAssertEqual("aGVsbG8=".hm_base64Decoded, "hello")
    }

    func testBase64Decoded_invalidString_returnsNil() {
        XCTAssertNil("###".hm_base64Decoded)
    }

    // MARK: - hm_camelCased

    func testCamelCased_withSpace() {
        XCTAssertEqual("Hello World".hm_camelCased, "helloWorld")
    }

    func testCamelCased_multipleWords() {
        XCTAssertEqual("hello world foo".hm_camelCased, "helloWorldFoo")
    }

    func testCamelCased_singleWord_lowercasesFirstCharacter() {
        XCTAssertEqual("HELLO".hm_camelCased, "hello")
    }

    func testCamelCased_emptyString_returnsEmpty() {
        XCTAssertEqual("".hm_camelCased, "")
    }

    // MARK: - hm_isValidUrl / hm_isValidHttpsUrl / hm_isValidHttpUrl / hm_isValidFileUrl

    func testIsValidUrl_normal() {
        XCTAssertTrue("https://www.example.com".hm_isValidUrl)
    }

    func testIsValidUrl_matchesSystemURLConstructor() {
        // iOS 17+ 的 URL 解析器会自动容错非法百分号转义（%zz 也能生成 URL），
        // hm_isValidUrl 只是 URL(string:) 的封装，这里验证与系统行为一致，不硬编码旧系统行为
        XCTAssertEqual("%zz".hm_isValidUrl, URL(string: "%zz") != nil)
        XCTAssertTrue("https://www.example.com".hm_isValidUrl)
    }

    func testIsValidHttpsUrl() {
        XCTAssertTrue("https://www.example.com".hm_isValidHttpsUrl)
        XCTAssertFalse("http://www.example.com".hm_isValidHttpsUrl)
        XCTAssertFalse("not a url".hm_isValidHttpsUrl)
    }

    func testIsValidHttpUrl() {
        XCTAssertTrue("http://www.example.com".hm_isValidHttpUrl)
        XCTAssertFalse("https://www.example.com".hm_isValidHttpUrl)
        XCTAssertFalse("ftp://www.example.com".hm_isValidHttpUrl)
    }

    func testIsValidFileUrl() {
        XCTAssertTrue("file:///tmp/demo.txt".hm_isValidFileUrl)
        XCTAssertFalse("https://www.example.com".hm_isValidFileUrl)
    }

    // MARK: - hm_withoutSpacesAndNewLines

    func testWithoutSpacesAndNewLines() {
        XCTAssertEqual("a b\nc d".hm_withoutSpacesAndNewLines, "abcd")
    }

    func testWithoutSpacesAndNewLines_keepsOtherCharacters() {
        XCTAssertEqual(" a\tb ".hm_withoutSpacesAndNewLines, "a\tb")
    }

    // MARK: - hm_length

    func testLength_ascii() {
        XCTAssertEqual("abc".hm_length, 3)
    }

    func testLength_chineseCountsByUTF16() {
        XCTAssertEqual("中文".hm_length, 2)
    }

    // MARK: - hm_url

    func testUrl_valid() {
        XCTAssertEqual("https://www.example.com/path".hm_url?.absoluteString,
                       "https://www.example.com/path")
    }

    func testUrl_matchesSystemURLConstructor() {
        XCTAssertEqual("%zz".hm_url, URL(string: "%zz"))
        XCTAssertEqual("https://www.example.com".hm_url, URL(string: "https://www.example.com"))
    }

    // MARK: - hm_isNumber / 数值转换

    func testIsNumber_integerAndDecimal() {
        XCTAssertTrue("123".hm_isNumber)
        XCTAssertTrue("12.5".hm_isNumber)
    }

    func testIsNumber_text_returnsFalse() {
        XCTAssertFalse("abc".hm_isNumber)
    }

    func testIntConversion() {
        XCTAssertEqual("42".hm_int, 42)
        XCTAssertNil("abc".hm_int)
        XCTAssertEqual("abc".hm_intValue, 0)
        XCTAssertEqual("42".hm_intValue, 42)
    }

    func testFloatConversion() {
        XCTAssertEqual("1.5".hm_float, 1.5)
        XCTAssertNil("abc".hm_float)
        XCTAssertEqual("abc".hm_floatValue, 0)
        XCTAssertEqual("1.5".hm_floatValue, 1.5)
    }

    func testDoubleConversion() {
        XCTAssertEqual("2.25".hm_double, 2.25)
        XCTAssertNil("abc".hm_double)
        XCTAssertEqual("abc".hm_doubleValue, 0)
        XCTAssertEqual("2.25".hm_doubleValue, 2.25)
    }

    func testUInt64Conversion() {
        XCTAssertEqual("99".hm_uInt64, 99)
        XCTAssertNil("abc".hm_uInt64)
        XCTAssertEqual("abc".hm_uInt64Value, 0)
        XCTAssertEqual("99".hm_uInt64Value, 99)
    }

    // MARK: - hm_bool / hm_boolValue

    func testBool_trueLowercase() {
        XCTAssertEqual("true".hm_bool, true)
    }

    func testBool_falseMixedCase() {
        XCTAssertEqual("FALSE".hm_bool, false)
    }

    func testBool_otherText_returnsNil() {
        XCTAssertNil("1".hm_bool)
        XCTAssertNil("abc".hm_bool)
    }

    func testBoolValue_defaultsToFalse() {
        XCTAssertTrue("true".hm_boolValue)
        XCTAssertFalse("abc".hm_boolValue)
    }

    // MARK: - hm_hexToInt

    func testHexToInt_uppercase() {
        XCTAssertEqual("1A".hm_hexToInt, 26)
    }

    func testHexToInt_lowercase() {
        XCTAssertEqual("ff".hm_hexToInt, 255)
    }

    func testHexToInt_zero() {
        XCTAssertEqual("0".hm_hexToInt, 0)
    }

    // MARK: - hm_toPinYin

    func testToPinYin_chinese() {
        XCTAssertEqual("中国".hm_toPinYin, "zhongguo")
    }

    func testToPinYin_ascii_keepsOriginal() {
        XCTAssertEqual("ABC".hm_toPinYin, "ABC")
    }

    // MARK: - hm_nsString

    func testNsString_pathComponent() {
        XCTAssertEqual("/tmp/demo.txt".hm_nsString.lastPathComponent, "demo.txt")
    }

    // MARK: - hm_urlEncoded / hm_urlDecoded

    func testUrlEncoded_andDecoded_roundTrip() {
        let encoded = "a b".hm_urlEncoded
        XCTAssertEqual(encoded, "a%20b")
        XCTAssertEqual(encoded.hm_urlDecoded, "a b")
    }

    func testUrlEncoded_queryReservedCharacters_areEscaped() {
        // query 参数值中的 & = + ? 必须编码，否则会破坏参数结构
        let encoded = "a=1&b=2".hm_urlEncoded
        XCTAssertFalse(encoded.contains("&"))
        XCTAssertFalse(encoded.contains("="))
        XCTAssertEqual(encoded.hm_urlDecoded, "a=1&b=2")
    }

    func testUrlDecoded_plainString_keepsOriginal() {
        XCTAssertEqual("abc".hm_urlDecoded, "abc")
    }

    // MARK: - hm_attributedString

    func testAttributedString() {
        XCTAssertEqual("hello".hm_attributedString.string, "hello")
    }

    // MARK: - hm_isMobilePhone / hm_isEmail / hm_isLink

    func testIsMobilePhone() {
        XCTAssertTrue("13812345678".hm_isMobilePhone)
        XCTAssertFalse("12345".hm_isMobilePhone)
        XCTAssertFalse("23812345678".hm_isMobilePhone)
    }

    func testIsEmail() {
        XCTAssertTrue("user_name@example.com".hm_isEmail)
        XCTAssertFalse("user@example".hm_isEmail)
    }

    func testIsLink() {
        XCTAssertTrue("https://www.example.com".hm_isLink)
        XCTAssertTrue("www.example.com".hm_isLink)
        XCTAssertFalse("just text".hm_isLink)
    }

    // MARK: - hm_queryParameters

    func testQueryParameters_decodesPercentEncoding() {
        let params = "a=1&b=%E4%B8%AD".hm_queryParameters
        XCTAssertEqual(params?["a"], "1")
        XCTAssertEqual(params?["b"], "中")
    }

    func testQueryParameters_duplicateKey_keepsLastValue() {
        XCTAssertEqual("a=1&a=2".hm_queryParameters?["a"], "2")
    }

    func testQueryParameters_emptyString_returnsEmptyDictionary() {
        XCTAssertEqual("".hm_queryParameters?.isEmpty, true)
    }

    // MARK: - hm_subString(start:length:)

    func testSubString_normal() {
        XCTAssertEqual("abcdef".hm_subString(start: 1, length: 3), "bcd")
    }

    func testSubString_defaultLength_returnsTail() {
        XCTAssertEqual("abcdef".hm_subString(start: 2), "cdef")
    }

    func testSubString_negativeStart_returnsWholeString() {
        XCTAssertEqual("abcdef".hm_subString(start: -1), "abcdef")
    }

    func testSubString_startBeyondEnd_returnsWholeString() {
        XCTAssertEqual("abc".hm_subString(start: 10), "abc")
    }

    func testSubString_lengthBeyondEnd_returnsTail() {
        XCTAssertEqual("abc".hm_subString(start: 1, length: 10), "bc")
    }

    // MARK: - hm_toDate(format:)

    func testToDate_defaultFormat_roundTrip() {
        let date = "2026-06-15 10:30:20".hm_toDate()
        XCTAssertNotNil(date)
        XCTAssertEqual(date?.hm_toString(), "2026-06-15 10:30:20")
    }

    func testToDate_customFormat() {
        let date = "2026/06/15".hm_toDate(format: "yyyy/MM/dd")
        XCTAssertEqual(date?.hm_year, 2026)
        XCTAssertEqual(date?.hm_month, 6)
        XCTAssertEqual(date?.hm_day, 15)
    }

    func testToDate_invalidString_returnsNil() {
        XCTAssertNil("not a date".hm_toDate())
    }

    // MARK: - hm_md5(digit:)

    func testMd5_32() {
        XCTAssertEqual("hello".hm_md5(), "5d41402abc4b2a76b9719d911017c592")
    }

    func testMd5_16_takesMiddle16Characters() {
        // 完整值 5d41402abc4b2a76b9719d911017c592，16 位取第 8~24 位（0-based）
        let full = "hello".hm_md5()
        XCTAssertEqual("hello".hm_md5(digit: 16), "bc4b2a76b9719d91")
        XCTAssertEqual("hello".hm_md5(digit: 16), String(full.dropFirst(8).prefix(16)))
    }

    func testMd5_emptyString() {
        XCTAssertEqual("".hm_md5(), "d41d8cd98f00b204e9800998ecf8427e")
    }

    // MARK: - hm_findForRegexInText

    func testFindForRegexInText_returnsMatches() {
        XCTAssertEqual("a1b22c333".hm_findForRegexInText("\\d+"), ["1", "22", "333"])
    }

    func testFindForRegexInText_noMatch_returnsEmpty() {
        XCTAssertEqual("abc".hm_findForRegexInText("\\d+"), [])
    }

    func testFindForRegexInText_invalidPattern_returnsEmpty() {
        XCTAssertEqual("abc".hm_findForRegexInText("["), [])
    }

    func testFindForRegexInText_emojiRanges() {
        XCTAssertEqual("😀1😀2".hm_findForRegexInText("\\d"), ["1", "2"])
    }

    // MARK: - hm_findForRegexInRange

    func testFindForRegexInRange_locations() {
        let ranges = "12ab34".hm_findForRegexInRange("\\d{2}")
        XCTAssertEqual(ranges.count, 2)
        XCTAssertEqual(ranges.first?.location, 0)
        XCTAssertEqual(ranges.first?.length, 2)
        XCTAssertEqual(ranges.last?.location, 4)
        XCTAssertEqual(ranges.last?.length, 2)
    }

    func testFindForRegexInRange_noMatch() {
        XCTAssertTrue("abc".hm_findForRegexInRange("\\d").isEmpty)
    }

    // MARK: - hm_regex(pattern:options:)

    func testRegex_defaultIgnoresCase() {
        XCTAssertTrue("ABC".hm_regex(pattern: "abc"))
    }

    func testRegex_caseSensitiveOptions() {
        XCTAssertFalse("ABC".hm_regex(pattern: "abc", options: []))
        XCTAssertTrue("abc".hm_regex(pattern: "abc", options: []))
    }

    func testRegex_invalidPattern_returnsFalse() {
        XCTAssertFalse("abc".hm_regex(pattern: "["))
    }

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

    // MARK: - hm_toImageFromBundle(aclass:)

    func testToImageFromBundle_missingImage_returnsNil() {
        XCTAssertNil("hm_not_exist_image".hm_toImageFromBundle())
    }

    // MARK: - hm_height(maxWidth:font:) / hm_width(maxHeight:font:)

    func testHeight_singleLine() {
        let height = "hello".hm_height(maxWidth: 300, font: .systemFont(ofSize: 17))
        XCTAssertGreaterThan(height, 0)
    }

    func testHeight_wrappedIsTallerThanSingleLine() {
        let text = String(repeating: "hello ", count: 40)
        let single = "hello".hm_height(maxWidth: 300, font: .systemFont(ofSize: 17))
        let wrapped = text.hm_height(maxWidth: 100, font: .systemFont(ofSize: 17))
        XCTAssertGreaterThan(wrapped, single)
    }

    func testWidth_returnsPositiveValue() {
        XCTAssertGreaterThan("hello".hm_width(maxHeight: 100, font: .systemFont(ofSize: 17)), 0)
    }

    func testHeightAndWidth_withAttributes() {
        let attributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 20)]
        XCTAssertGreaterThan("hello".hm_height(maxWidth: 200, attributes: attributes), 0)
        XCTAssertGreaterThan("hello".hm_width(maxHeight: 200, attributes: attributes), 0)
    }
}
