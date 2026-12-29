//
//  CGRectExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class CGRectExtensionTest: XCTestCase {

    // MARK: - hm_x

    func testX_getAndSet() {
        var rect = CGRect(x: 1, y: 2, width: 10, height: 20)
        XCTAssertEqual(rect.hm_x, 1)
        rect.hm_x = 5
        XCTAssertEqual(rect.hm_x, 5)
        XCTAssertEqual(rect, CGRect(x: 5, y: 2, width: 10, height: 20))
    }

    // MARK: - hm_y

    func testY_getAndSet() {
        var rect = CGRect(x: 1, y: 2, width: 10, height: 20)
        XCTAssertEqual(rect.hm_y, 2)
        rect.hm_y = 8
        XCTAssertEqual(rect.hm_y, 8)
        XCTAssertEqual(rect, CGRect(x: 1, y: 8, width: 10, height: 20))
    }

    // MARK: - hm_width

    func testWidth_getAndSet() {
        var rect = CGRect(x: 1, y: 2, width: 10, height: 20)
        XCTAssertEqual(rect.hm_width, 10)
        rect.hm_width = 30
        XCTAssertEqual(rect.hm_width, 30)
        XCTAssertEqual(rect, CGRect(x: 1, y: 2, width: 30, height: 20))
    }

    // MARK: - hm_height

    func testHeight_getAndSet() {
        var rect = CGRect(x: 1, y: 2, width: 10, height: 20)
        XCTAssertEqual(rect.hm_height, 20)
        rect.hm_height = 40
        XCTAssertEqual(rect.hm_height, 40)
        XCTAssertEqual(rect, CGRect(x: 1, y: 2, width: 10, height: 40))
    }

    // MARK: - hm_area

    func testArea() {
        XCTAssertEqual(CGRect(x: 0, y: 0, width: 4, height: 5).hm_area, 20)
    }

    func testArea_zeroSize() {
        XCTAssertEqual(CGRect(x: 3, y: 3, width: 0, height: 5).hm_area, 0)
    }

    // MARK: - init(x:y:w:h:)

    func testInitWithShortParameterNames() {
        let rect = CGRect(x: 1, y: 2, w: 3, h: 4)
        XCTAssertEqual(rect, CGRect(x: 1, y: 2, width: 3, height: 4))
    }
}
