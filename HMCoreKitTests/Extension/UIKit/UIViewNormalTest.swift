//
//  UIViewNormalTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

private final class HMContainerViewController: UIViewController {}

final class UIViewNormalTest: XCTestCase {

    // MARK: - init(superView:padding:)

    func testInitWithSuperViewAndPadding_setsFrameFromParentBounds() {
        let superView = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 60))

        let view = UIView(superView: superView, padding: 10)

        XCTAssertEqual(view.frame, CGRect(x: 10, y: 10, width: 80, height: 40))
    }

    func testInitWithSuperViewAndPadding_zeroPadding_fillsParent() {
        let superView = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 60))

        let view = UIView(superView: superView, padding: 0)

        XCTAssertEqual(view.frame, superView.bounds)
    }

    func testInitWithSuperViewAndPadding_doesNotAddToParent() {
        let superView = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 60))

        _ = UIView(superView: superView, padding: 5)

        XCTAssertEqual(superView.subviews.count, 0)
    }

    // MARK: - init(superView:)

    func testInitWithSuperView_matchesParentSize() {
        let superView = UIView(frame: CGRect(x: 5, y: 5, width: 120, height: 80))

        let view = UIView(superView: superView)

        XCTAssertEqual(view.frame, CGRect(x: 0, y: 0, width: 120, height: 80))
    }

    // MARK: - init(color:)

    func testInitWithColor_setsBackgroundColor() {
        let view = UIView(color: .red)
        XCTAssertEqual(view.backgroundColor, .red)
    }

    func testInitWithColor_usesScreenSize() {
        let view = UIView(color: .blue)
        XCTAssertEqual(view.frame.size, CGSize(width: HM.width, height: HM.height))
    }

    // MARK: - hm_viewController()

    func testViewController_returnsOwningController() {
        let vc = UIViewController()
        vc.view.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        let child = UIView()
        vc.view.addSubview(child)

        XCTAssertTrue(child.hm_viewController() === vc)
    }

    func testViewController_detachedView_returnsNil() {
        XCTAssertNil(UIView().hm_viewController())
    }

    // MARK: - hm_findController(controller:)

    func testFindController_specificType_returnsMatchingController() {
        let container = HMContainerViewController()
        container.view.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        let child = UIView()
        container.view.addSubview(child)

        XCTAssertTrue(child.hm_findController(controller: HMContainerViewController.self) === container)
    }

    func testFindController_unmatchedType_returnsNil() {
        let container = HMContainerViewController()
        container.view.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        let child = UIView()
        container.view.addSubview(child)

        XCTAssertNil(child.hm_findController(controller: UITableViewController.self))
    }

    // MARK: - hm_toImage()

    func testToImage_nonEmptyBounds_returnsImage() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 10))
        view.backgroundColor = .red

        let image = view.hm_toImage()

        XCTAssertEqual(image.size, CGSize(width: 20, height: 10))
    }

    func testToImage_zeroBounds_returnsEmptyImage() {
        let view = UIView(frame: .zero)

        let image = view.hm_toImage()

        XCTAssertEqual(image.size, .zero)
    }

    // MARK: - hm_rootView()

    func testRootView_returnsTopmostSuperview() {
        let root = UIView()
        let middle = UIView()
        let leaf = UIView()
        root.addSubview(middle)
        middle.addSubview(leaf)

        XCTAssertTrue(leaf.hm_rootView() === root)
    }

    func testRootView_detachedView_returnsSelf() {
        let view = UIView()
        XCTAssertTrue(view.hm_rootView() === view)
    }

    // MARK: - hm_setHugAndCompress(priority:axis:)

    func testSetHugAndCompress_horizontal() {
        let view = UIView()

        view.hm_setHugAndCompress(priority: 750, axis: .horizontal)

        XCTAssertEqual(view.contentHuggingPriority(for: .horizontal), UILayoutPriority(750))
        XCTAssertEqual(view.contentCompressionResistancePriority(for: .horizontal), UILayoutPriority(750))
    }

    func testSetHugAndCompress_vertical() {
        let view = UIView()

        view.hm_setHugAndCompress(priority: 250, axis: .vertical)

        XCTAssertEqual(view.contentHuggingPriority(for: .vertical), UILayoutPriority(250))
        XCTAssertEqual(view.contentCompressionResistancePriority(for: .vertical), UILayoutPriority(250))
    }

    // MARK: - hm_loadNib

    func testLoadNib_missingNib_returnsNil() {
        // nib 资源不存在时应返回 nil，而不是 fatalError
        XCTAssertNil(UIView.hm_loadNib())
    }
}
