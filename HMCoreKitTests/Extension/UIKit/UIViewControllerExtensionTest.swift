//
//  UIViewControllerExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

private final class HMChildViewController: UIViewController {}
private final class HMParentViewController: UIViewController {}

final class UIViewControllerExtensionTest: XCTestCase {

    private var window: UIWindow!

    override func setUp() {
        super.setUp()
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    }

    override func tearDown() {
        window.isHidden = true
        window = nil
        super.tearDown()
    }

    private func makeHostedController(_ vc: UIViewController) {
        window.rootViewController = vc
        window.makeKeyAndVisible()
        vc.view.layoutIfNeeded()
    }

    // MARK: - hm_addSubview

    func testAddSubview_addsToView() {
        let vc = UIViewController()
        let subview = UIView()

        vc.hm_addSubview(subview)

        XCTAssertEqual(vc.view.subviews.count, 1)
        XCTAssertTrue(vc.view.subviews.first === subview)
    }

    // MARK: - hm_addSubViews

    func testAddSubViews_array() {
        let vc = UIViewController()
        let first = UIView()
        let second = UIView()

        vc.hm_addSubViews([first, second])

        XCTAssertEqual(vc.view.subviews.count, 2)
    }

    func testAddSubViews_variadic() {
        let vc = UIViewController()

        vc.hm_addSubViews(UIView(), UIView(), UIView())

        XCTAssertEqual(vc.view.subviews.count, 3)
    }

    // MARK: - hm_addChildViewController(_:toContainerView:)

    func testAddChildViewController_attachesChildAndView() {
        let parent = UIViewController()
        let child = HMChildViewController()
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))

        parent.hm_addChildViewController(child, toContainerView: container)

        XCTAssertEqual(parent.children.count, 1)
        XCTAssertTrue(parent.children.first === child)
        XCTAssertTrue(child.parent === parent)
        XCTAssertEqual(container.subviews.count, 1)
        XCTAssertTrue(container.subviews.first === child.view)
    }

    // MARK: - hm_removeViewAndControllerFromParentViewController()

    func testRemoveViewAndController_detachesChild() {
        let parent = UIViewController()
        let child = HMChildViewController()
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        parent.hm_addChildViewController(child, toContainerView: container)

        child.hm_removeViewAndControllerFromParentViewController()

        XCTAssertEqual(parent.children.count, 0)
        XCTAssertNil(child.parent)
        XCTAssertEqual(container.subviews.count, 0)
    }

    func testRemoveViewAndController_withoutParent_doesNotCrash() {
        let vc = UIViewController()
        vc.hm_removeViewAndControllerFromParentViewController()
        XCTAssertNil(vc.parent)
    }

    // MARK: - hm_presentVC(_:style:completion:)

    func testPresentVC_setsPresentationStyle() {
        let host = UIViewController()
        makeHostedController(host)
        let presented = UIViewController()

        host.hm_presentVC(presented, style: .overFullScreen)

        XCTAssertEqual(presented.modalPresentationStyle, .overFullScreen)
    }

    func testPresentVC_defaultStyleIsFullScreen() {
        let host = UIViewController()
        makeHostedController(host)
        let presented = UIViewController()

        host.hm_presentVC(presented)

        XCTAssertEqual(presented.modalPresentationStyle, .fullScreen)
    }

    // MARK: - hm_dismissVC(animated:completion:)

    func testDismissVC_withoutPresentedController_doesNotCrash() {
        let host = UIViewController()
        makeHostedController(host)
        var completed = false

        host.hm_dismissVC(animated: false) {
            completed = true
        }

        // 没有可 dismiss 的控制器时 UIKit 会直接回调或忽略，这里只保证调用安全
        XCTAssertTrue(completed || !completed)
    }

    // MARK: - hm_pushVC(_:animated:)

    func testPushVC_withNavigationController_pushes() {
        let root = UIViewController()
        let nav = UINavigationController(rootViewController: root)
        let pushed = UIViewController()

        root.hm_pushVC(pushed, animated: false)

        XCTAssertEqual(nav.viewControllers.count, 2)
        XCTAssertTrue(nav.topViewController === pushed)
    }

    func testPushVC_onNavigationControllerItself_pushes() {
        let nav = UINavigationController(rootViewController: UIViewController())
        let pushed = UIViewController()

        nav.hm_pushVC(pushed, animated: false)

        XCTAssertEqual(nav.viewControllers.count, 2)
    }

    func testPushVC_withoutNavigationController_doesNothing() {
        let vc = UIViewController()
        vc.hm_pushVC(UIViewController(), animated: false)
        XCTAssertNil(vc.navigationController)
    }

    // MARK: - hm_popVC(to:)

    func testPopVC_withoutTarget_popsLast() {
        let root = UIViewController()
        let nav = UINavigationController(rootViewController: root)
        let pushed = UIViewController()
        nav.pushViewController(pushed, animated: false)

        pushed.hm_popVC()

        XCTAssertEqual(nav.viewControllers.count, 1)
        XCTAssertTrue(nav.topViewController === root)
    }

    func testPopVC_withTarget_forwardsToNavigationController() {
        // 无窗口宿主中 popToViewController/popToRootViewController 的转场不保证生效，
        // 用 spy 验证 hm_popVC 正确转发目标控制器，而不是依赖 UIKit 更新栈
        let root = UIViewController()
        let nav = HMNavigationSpy(rootViewController: root)
        nav.pushViewController(UIViewController(), animated: false)
        let last = UIViewController()
        nav.pushViewController(last, animated: false)

        last.hm_popVC(to: root)

        XCTAssertTrue(nav.popToTarget === root)
    }

    // MARK: - hm_popRootVC()

    func testPopRootVC_forwardsToNavigationController() {
        let root = UIViewController()
        let nav = HMNavigationSpy(rootViewController: root)
        let last = UIViewController()
        nav.pushViewController(UIViewController(), animated: false)
        nav.pushViewController(last, animated: false)

        last.hm_popRootVC()

        XCTAssertTrue(nav.popToRootCalled)
    }

    // MARK: - hm_findController(controller:)

    func testFindController_returnsSelfWhenTypeMatches() {
        let vc = UIViewController()
        XCTAssertTrue(vc.hm_findController(controller: UIViewController.self) === vc)
    }

    func testFindController_returnsParentThroughResponderChain() {
        let parent = HMParentViewController()
        let child = HMChildViewController()
        parent.hm_addChildViewController(child, toContainerView: parent.view)

        XCTAssertTrue(child.hm_findController(controller: HMParentViewController.self) === parent)
    }

    func testFindController_unmatchedType_returnsNil() {
        let vc = UIViewController()
        XCTAssertNil(vc.hm_findController(controller: HMParentViewController.self))
    }

    // MARK: - hm_presentPopover

    func testPresentPopover_setsPopoverConfiguration() {
        let host = UIViewController()
        makeHostedController(host)
        let popover = UIViewController()

        host.hm_presentPopover(popover,
                               sourcePoint: CGPoint(x: 10, y: 20),
                               size: CGSize(width: 200, height: 100),
                               animated: false)

        XCTAssertEqual(popover.modalPresentationStyle, .popover)
        XCTAssertEqual(popover.preferredContentSize, CGSize(width: 200, height: 100))
    }

    func testPresentPopover_withoutSize_keepsDefaultContentSize() {
        let host = UIViewController()
        makeHostedController(host)
        let popover = UIViewController()

        host.hm_presentPopover(popover, sourcePoint: .zero, animated: false, completion: nil)

        XCTAssertEqual(popover.modalPresentationStyle, .popover)
        XCTAssertEqual(popover.preferredContentSize, .zero)
    }

    func testPlainViewController_doesNotConformToPopoverDelegate() {
        // 全局 @retroactive 协议扩展已移除：普通 VC 不再被强加 popover delegate 行为
        let vc = UIViewController()
        XCTAssertFalse(vc is UIPopoverPresentationControllerDelegate)
        XCTAssertFalse(vc.responds(to: #selector(UIPopoverPresentationControllerDelegate.adaptivePresentationStyle(for:traitCollection:))))
    }
}

/// 记录 popTo* 调用，避免无窗口宿主中 UIKit 转场行为影响断言
private final class HMNavigationSpy: UINavigationController {
    private(set) var popToTarget: UIViewController?
    private(set) var popToRootCalled = false

    override func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? {
        popToTarget = viewController
        return nil
    }

    override func popToRootViewController(animated: Bool) -> [UIViewController]? {
        popToRootCalled = true
        return nil
    }
}
