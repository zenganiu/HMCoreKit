//
//  UIViewFrameTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIViewFrameTest: XCTestCase {

    private func makeView() -> UIView {
        UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 50))
    }

    // MARK: - hm_x / hm_y

    func testX_getAndSet_keepsOtherComponents() {
        let view = makeView()
        XCTAssertEqual(view.hm_x, 10)
        view.hm_x = 30
        XCTAssertEqual(view.frame, CGRect(x: 30, y: 20, width: 100, height: 50))
    }

    func testY_getAndSet_keepsOtherComponents() {
        let view = makeView()
        XCTAssertEqual(view.hm_y, 20)
        view.hm_y = 5
        XCTAssertEqual(view.frame, CGRect(x: 10, y: 5, width: 100, height: 50))
    }

    // MARK: - hm_width / hm_height

    func testWidth_getAndSet_keepsOrigin() {
        let view = makeView()
        XCTAssertEqual(view.hm_width, 100)
        view.hm_width = 200
        XCTAssertEqual(view.frame, CGRect(x: 10, y: 20, width: 200, height: 50))
    }

    func testHeight_getAndSet_keepsOrigin() {
        let view = makeView()
        XCTAssertEqual(view.hm_height, 50)
        view.hm_height = 80
        XCTAssertEqual(view.frame, CGRect(x: 10, y: 20, width: 100, height: 80))
    }

    // MARK: - hm_left / hm_right

    func testLeft_matchesX() {
        let view = makeView()
        XCTAssertEqual(view.hm_left, 10)
        view.hm_left = 0
        XCTAssertEqual(view.hm_x, 0)
    }

    func testRight_getAndSet_keepsWidth() {
        let view = makeView()
        XCTAssertEqual(view.hm_right, 110)
        view.hm_right = 200
        XCTAssertEqual(view.hm_x, 100)
        XCTAssertEqual(view.hm_width, 100)
    }

    // MARK: - hm_top / hm_bottom

    func testTop_matchesY() {
        let view = makeView()
        XCTAssertEqual(view.hm_top, 20)
        view.hm_top = 2
        XCTAssertEqual(view.hm_y, 2)
    }

    func testBottom_getAndSet_keepsHeight() {
        let view = makeView()
        XCTAssertEqual(view.hm_bottom, 70)
        view.hm_bottom = 100
        XCTAssertEqual(view.hm_y, 50)
        XCTAssertEqual(view.hm_height, 50)
    }

    // MARK: - hm_origin

    func testOrigin_getAndSet_keepsSize() {
        let view = makeView()
        XCTAssertEqual(view.hm_origin, CGPoint(x: 10, y: 20))
        view.hm_origin = CGPoint(x: 1, y: 2)
        XCTAssertEqual(view.frame, CGRect(x: 1, y: 2, width: 100, height: 50))
    }

    // MARK: - hm_centerX / hm_centerY

    func testCenterX_getAndSet() {
        let view = makeView()
        XCTAssertEqual(view.hm_centerX, 60)
        view.hm_centerX = 0
        XCTAssertEqual(view.center.x, 0)
    }

    func testCenterY_getAndSet() {
        let view = makeView()
        XCTAssertEqual(view.hm_centerY, 45)
        view.hm_centerY = 0
        XCTAssertEqual(view.center.y, 0)
    }

    // MARK: - hm_size

    func testSize_getAndSet_keepsOrigin() {
        let view = makeView()
        XCTAssertEqual(view.hm_size, CGSize(width: 100, height: 50))
        view.hm_size = CGSize(width: 30, height: 40)
        XCTAssertEqual(view.frame, CGRect(x: 10, y: 20, width: 30, height: 40))
    }
}
