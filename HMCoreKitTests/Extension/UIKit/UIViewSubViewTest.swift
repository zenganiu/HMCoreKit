//
//  UIViewSubViewTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIViewSubViewTest: XCTestCase {

    // MARK: - hm_addSubviews

    func testAddSubviews_array_keepsOrder() {
        let parent = UIView()
        let first = UIView()
        let second = UIView()

        parent.hm_addSubviews([first, second])

        XCTAssertEqual(parent.subviews.count, 2)
        XCTAssertTrue(parent.subviews[0] === first)
        XCTAssertTrue(parent.subviews[1] === second)
    }

    func testAddSubviews_variadic() {
        let parent = UIView()
        let first = UIView()
        let second = UIView()

        parent.hm_addSubviews(first, second)

        XCTAssertEqual(parent.subviews.count, 2)
    }

    func testAddSubviews_emptyArray() {
        let parent = UIView()
        parent.hm_addSubviews([])
        XCTAssertEqual(parent.subviews.count, 0)
    }

    // MARK: - hm_removeSubviews()

    func testRemoveSubviews_removesAll() {
        let parent = UIView()
        parent.addSubview(UIView())
        parent.addSubview(UIView())

        parent.hm_removeSubviews()

        XCTAssertEqual(parent.subviews.count, 0)
    }

    func testRemoveSubviews_noSubviews() {
        let parent = UIView()
        parent.hm_removeSubviews()
        XCTAssertEqual(parent.subviews.count, 0)
    }

    // MARK: - hm_resizeToFitSubviews()

    func testResizeToFitSubviews_usesLargestRightAndBottom() {
        let parent = UIView(frame: CGRect(x: 10, y: 20, width: 5, height: 5))
        parent.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 10)))
        parent.addSubview(UIView(frame: CGRect(x: 10, y: 5, width: 20, height: 60)))

        parent.hm_resizeToFitSubviews()

        XCTAssertEqual(parent.frame, CGRect(x: 10, y: 20, width: 40, height: 65))
    }

    func testResizeToFitSubviews_noSubviews_setsZeroSize() {
        let parent = UIView(frame: CGRect(x: 3, y: 4, width: 50, height: 50))

        parent.hm_resizeToFitSubviews()

        XCTAssertEqual(parent.frame, CGRect(x: 3, y: 4, width: 0, height: 0))
    }

    // MARK: - hm_resizeToFitSubviews(_:)

    func testResizeToFitSubviews_ignoresGivenTags() {
        let parent = UIView(frame: CGRect(x: 0, y: 0, width: 5, height: 5))
        let ignored = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        ignored.tag = 99
        parent.addSubview(ignored)
        parent.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 40)))

        parent.hm_resizeToFitSubviews([99])

        XCTAssertEqual(parent.frame, CGRect(x: 0, y: 0, width: 30, height: 40))
    }

    // MARK: - hm_resizeToFitWidth() / hm_resizeToFitHeight()

    func testResizeToFitWidth_keepsHeight() {
        let label = UILabel(text: String(repeating: "hello ", count: 20))
        label.font = .systemFont(ofSize: 17)
        label.frame = CGRect(x: 0, y: 0, width: 50, height: 30)

        label.hm_resizeToFitWidth()

        XCTAssertEqual(label.hm_height, 30)
    }

    func testResizeToFitHeight_keepsWidth() {
        let label = UILabel(text: "hello")
        label.font = .systemFont(ofSize: 17)
        label.frame = CGRect(x: 0, y: 0, width: 120, height: 30)

        label.hm_resizeToFitHeight()

        XCTAssertEqual(label.hm_width, 120)
    }

    // MARK: - 偏移计算

    func testLeftOffset() {
        let view = UIView(frame: CGRect(x: 10, y: 0, width: 100, height: 10))
        XCTAssertEqual(view.hm_leftOffset(4), 6)
    }

    func testRightOffset() {
        let view = UIView(frame: CGRect(x: 10, y: 0, width: 100, height: 10))
        XCTAssertEqual(view.hm_rightOffset(4), 114)
    }

    func testTopOffset() {
        let view = UIView(frame: CGRect(x: 0, y: 8, width: 10, height: 10))
        XCTAssertEqual(view.hm_topOffset(3), 5)
    }

    func testBottomOffset() {
        let view = UIView(frame: CGRect(x: 0, y: 8, width: 10, height: 10))
        XCTAssertEqual(view.hm_bottomOffset(3), 21)
    }

    func testAlignRight() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 10))
        XCTAssertEqual(view.hm_alignRight(10), 90)
    }

    // MARK: - hm_reorderSubViews(_:tagsToIgnore:)

    func testReorderSubViews_stacksAndReturnsTotalHeight() {
        let parent = UIView()
        parent.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 20)))
        parent.addSubview(UIView(frame: CGRect(x: 0, y: 50, width: 10, height: 30)))

        let total = parent.hm_reorderSubViews(true)

        XCTAssertEqual(total, 50)
        XCTAssertEqual(parent.subviews[0].frame, CGRect(x: 0, y: 0, width: 10, height: 20))
        XCTAssertEqual(parent.subviews[1].frame, CGRect(x: 0, y: 20, width: 10, height: 30))
    }

    func testReorderSubViews_withoutReorder_keepsFrames() {
        let parent = UIView()
        parent.addSubview(UIView(frame: CGRect(x: 0, y: 30, width: 10, height: 20)))

        let total = parent.hm_reorderSubViews(false)

        XCTAssertEqual(total, 20)
        XCTAssertEqual(parent.subviews[0].frame, CGRect(x: 0, y: 30, width: 10, height: 20))
    }

    func testReorderSubViews_ignoresTagsAndHiddenViews() {
        let parent = UIView()
        let hidden = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 100))
        hidden.isHidden = true
        let ignored = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 100))
        ignored.tag = 7
        parent.addSubview(hidden)
        parent.addSubview(ignored)
        parent.addSubview(UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 15)))

        let total = parent.hm_reorderSubViews(true, tagsToIgnore: [7])

        XCTAssertEqual(total, 15)
    }

    // MARK: - hm_centerXInSuperView / hm_centerYInSuperView / hm_centerInSuperView

    func testCenterXInSuperView() {
        let parent = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        let child = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        parent.addSubview(child)

        child.hm_centerXInSuperView()

        XCTAssertEqual(child.hm_x, 75)
    }

    func testCenterYInSuperView() {
        let parent = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        let child = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        parent.addSubview(child)

        child.hm_centerYInSuperView()

        XCTAssertEqual(child.hm_y, 25)
    }

    func testCenterInSuperView() {
        let parent = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        let child = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        parent.addSubview(child)

        child.hm_centerInSuperView()

        XCTAssertEqual(child.hm_x, 75)
        XCTAssertEqual(child.hm_y, 25)
    }
}
