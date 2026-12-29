//
//  UIFontExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIFontExtensionTest: XCTestCase {

    // MARK: - hm_font(_:type:size:)

    func testFont_existingType_returnsRequestedSize() throws {
        let font = try XCTUnwrap(UIFont.hm_font(.HelveticaNeue, type: .Bold, size: 16))
        XCTAssertEqual(font.pointSize, 16)
        XCTAssertTrue(font.fontName.contains("Bold"))
    }

    func testFont_noneType_fallsBackToBaseFontName() throws {
        let font = try XCTUnwrap(UIFont.hm_font(.HelveticaNeue, type: .None, size: 12))
        XCTAssertEqual(font.pointSize, 12)
        XCTAssertEqual(font.fontName, "HelveticaNeue")
    }

    func testFont_missingType_fallsBackToRegular() throws {
        // HelveticaNeue-Heavy 在 iOS 上不存在，应回退到 Regular 或基础字体
        let font = try XCTUnwrap(UIFont.hm_font(.HelveticaNeue, type: .Heavy, size: 14))
        XCTAssertEqual(font.pointSize, 14)
    }

    func testFont_unknownFamily_returnsNil() {
        // SanFranciscoDisplay 不是 iOS 注册的字体名，基础字体名同样取不到
        XCTAssertNil(UIFont.hm_font(.SanFranciscoDisplay, type: .Bold, size: 14))
        XCTAssertNil(UIFont.hm_font(.SanFranciscoDisplay, type: .None, size: 14))
    }

    func testFontType_rawValuesMatchSuffix() {
        XCTAssertEqual(URFontType.None.rawValue, "")
        XCTAssertEqual(URFontType.Regular.rawValue, "Regular")
        XCTAssertEqual(URFontType.DemiBold.rawValue, "DemiBold")
    }

    func testFontName_rawValues() {
        XCTAssertEqual(URFontName.HelveticaNeue.rawValue, "HelveticaNeue")
        XCTAssertEqual(URFontName.AvenirNext.rawValue, "AvenirNext")
    }
}
