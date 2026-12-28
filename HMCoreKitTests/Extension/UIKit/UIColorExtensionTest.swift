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
}