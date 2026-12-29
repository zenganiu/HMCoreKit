//
//  UIColorExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIColorExtensionTest: XCTestCase {

    // MARK: - hm_toHexStr

    func testToHexStr_rgbComponents() {
        XCTAssertEqual(UIColor(red: 1, green: 0, blue: 0, alpha: 1).hm_toHexStr(), "#ff0000")
        XCTAssertEqual(UIColor(red: 0, green: 128.0 / 255.0, blue: 1, alpha: 1).hm_toHexStr(), "#0080ff")
        XCTAssertEqual(UIColor(red: 0, green: 0, blue: 0, alpha: 1).hm_toHexStr(), "#000000")
    }

    func testToHexStr_grayscaleComponents() {
        // UIColor(white:alpha:) 的 cgColor.components 只有 2 个分量（白度 + 透明度）
        XCTAssertEqual(UIColor(white: 1, alpha: 1).hm_toHexStr(), "#ffffff")
        XCTAssertEqual(UIColor(white: 0, alpha: 1).hm_toHexStr(), "#000000")
        // 0.5 * 255 = 127.5，四舍五入为 128（0x80）
        XCTAssertEqual(UIColor(white: 0.5, alpha: 1).hm_toHexStr(), "#808080")
    }

    func testToHexStr_roundsInsteadOfTruncating() {
        // 0.5 * 255 = 127.5：截断会得到 0x7f，四舍五入应为 0x80
        XCTAssertEqual(UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1).hm_toHexStr(), "#808080")
    }

    func testToHexStr_ignoresAlpha() {
        XCTAssertEqual(UIColor(red: 1, green: 0, blue: 0, alpha: 0.3).hm_toHexStr(), "#ff0000")
        XCTAssertEqual(UIColor(white: 1, alpha: 0.1).hm_toHexStr(), "#ffffff")
    }

    func testToHexStr_cmykColorSpace_doesNotCrash() {
        // CMYK 的 cgColor.components 有 5 个分量，原实现会数组越界
        let colorSpace = CGColorSpaceCreateDeviceCMYK()
        let components: [CGFloat] = [0, 1, 1, 0, 1]
        guard let cgColor = CGColor(colorSpace: colorSpace, components: components) else {
            return XCTFail("无法创建 CMYK CGColor")
        }
        let color = UIColor(cgColor: cgColor)

        let hex = color.hm_toHexStr()

        XCTAssertEqual(hex.count, 7)
        XCTAssertTrue(hex.hasPrefix("#"))
        XCTAssertTrue(hex.dropFirst().allSatisfy { $0.isHexDigit })
    }

    // MARK: - hm_random()

    func testRandom_returnsValidColor() {
        let color = UIColor.hm_random()
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        XCTAssertTrue(color.getRed(&r, green: &g, blue: &b, alpha: &a))
        XCTAssertEqual(a, 1, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(r, 0)
        XCTAssertLessThanOrEqual(r, 1)
        XCTAssertGreaterThanOrEqual(g, 0)
        XCTAssertLessThanOrEqual(g, 1)
        XCTAssertGreaterThanOrEqual(b, 0)
        XCTAssertLessThanOrEqual(b, 1)
    }

    // MARK: - hm_toImage()

    func testToImage_returnsOnePointImage() throws {
        let image = try XCTUnwrap(UIColor.red.hm_toImage())
        XCTAssertEqual(image.size, CGSize(width: 1, height: 1))
    }

    // MARK: - init(r:g:b:a:)

    func testInitWithRGB255() {
        let color = UIColor(r: 255, g: 0, b: 0, a: 1)
        XCTAssertEqual(color.hm_toHexStr(), "#ff0000")
    }

    func testInitWithRGB255_alpha() {
        let color = UIColor(r: 0, g: 0, b: 255, a: 0.5)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        XCTAssertTrue(color.getRed(&r, green: &g, blue: &b, alpha: &a))
        XCTAssertEqual(a, 0.5, accuracy: 0.001)
        XCTAssertEqual(b, 1, accuracy: 0.001)
    }

    // MARK: - init(hexStr:)

    func testInitHexStr_threeDigits() {
        XCTAssertEqual(UIColor(hexStr: "fff").hm_toHexStr(), "#ffffff")
        XCTAssertEqual(UIColor(hexStr: "#f00").hm_toHexStr(), "#ff0000")
    }

    func testInitHexStr_sixDigits() {
        XCTAssertEqual(UIColor(hexStr: "#0000FF").hm_toHexStr(), "#0000ff")
        XCTAssertEqual(UIColor(hexStr: "00ff00").hm_toHexStr(), "#00ff00")
    }

    func testInitHexStr_eightDigits_usesAlpha() {
        let color = UIColor(hexStr: "FF000080")
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        XCTAssertTrue(color.getRed(&r, green: &g, blue: &b, alpha: &a))
        XCTAssertEqual(r, 1, accuracy: 0.01)
        XCTAssertEqual(a, 128.0 / 255.0, accuracy: 0.01)
    }

    func testInitHexStr_trimsWhitespace() {
        XCTAssertEqual(UIColor(hexStr: "  f00  ").hm_toHexStr(), "#ff0000")
    }

    func testInitHexStr_invalid_fallsBackToWhite() {
        XCTAssertEqual(UIColor(hexStr: "GGG").hm_toHexStr(), "#ffffff")
        XCTAssertEqual(UIColor(hexStr: "12345").hm_toHexStr(), "#ffffff")
        XCTAssertEqual(UIColor(hexStr: "").hm_toHexStr(), "#ffffff")
    }

    // MARK: - init(hex:)（已废弃，保持兼容）

    func testInitHex_deprecated_stillWorks() {
        XCTAssertEqual(UIColor(hex: "#0000FF").hm_toHexStr(), "#0000ff")
    }

    // MARK: - init(hex:alpha:)（已废弃，保持兼容）

    func testInitHexWithAlpha_deprecated_stillWorks() {
        let color = UIColor(hex: "#FF0000", alpha: 0.25)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        XCTAssertTrue(color.getRed(&r, green: &g, blue: &b, alpha: &a))
        XCTAssertEqual(a, 0.25, accuracy: 0.001)
        XCTAssertEqual(r, 1, accuracy: 0.01)
    }
}