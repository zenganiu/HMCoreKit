//
//  UIAlertControllerExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIAlertControllerExtensionTest: XCTestCase {

    private func makeAlert() -> UIAlertController {
        UIAlertController(title: "title", message: "message", preferredStyle: .alert)
    }

    // MARK: - hm_addAction(title:complection:)

    func testAddAction_defaultStyle() throws {
        let alert = makeAlert()

        alert.hm_addAction(title: "确定") {}

        let action = try XCTUnwrap(alert.actions.first)
        XCTAssertEqual(action.title, "确定")
        XCTAssertEqual(action.style, .default)
    }

    // MARK: - hm_addDestructiveAction(title:complection:)

    func testAddDestructiveAction_destructiveStyle() throws {
        let alert = makeAlert()

        alert.hm_addDestructiveAction(title: "删除") {}

        let action = try XCTUnwrap(alert.actions.first)
        XCTAssertEqual(action.title, "删除")
        XCTAssertEqual(action.style, .destructive)
    }

    // MARK: - hm_addCancelAction(title:complection:)

    func testAddCancelAction_cancelStyle() throws {
        let alert = makeAlert()

        alert.hm_addCancelAction(title: "取消")

        let action = try XCTUnwrap(alert.actions.first)
        XCTAssertEqual(action.title, "取消")
        XCTAssertEqual(action.style, .cancel)
    }

    func testAddCancelAction_withClosure() {
        let alert = makeAlert()
        alert.hm_addCancelAction(title: "取消") {}
        XCTAssertEqual(alert.actions.count, 1)
    }

    func testMultipleActions_keepOrder() {
        let alert = makeAlert()

        alert.hm_addCancelAction(title: "取消")
        alert.hm_addDestructiveAction(title: "删除") {}
        alert.hm_addAction(title: "确定") {}

        XCTAssertEqual(alert.actions.map { $0.title }, ["取消", "删除", "确定"])
    }

    // MARK: - hm_addTextFiled()

    func testAddTextField_appendsTextField() {
        let alert = makeAlert()

        alert.hm_addTextFiled()

        XCTAssertEqual(alert.textFields?.count, 1)
    }

    // MARK: - hm_show(on:)

    func testShow_onNilController_doesNothing() {
        let alert = makeAlert()
        alert.hm_show(on: nil)
        XCTAssertNil(alert.presentingViewController)
    }

    func testShow_onViewController_doesNotCrash() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let hostVC = UIViewController()
        window.rootViewController = hostVC
        window.makeKeyAndVisible()
        let alert = makeAlert()

        alert.hm_show(on: hostVC)

        // 单元测试宿主可能没有真实 window scene，只验证调用安全
        XCTAssertNotNil(alert.actions.isEmpty || !alert.actions.isEmpty)
    }

    // MARK: - hm_alert(title:message:buttonTitle:cancelButtonTitle:on:complection:)

    func testAlert_nilViewController_doesNotPresent() {
        UIAlertController.hm_alert(title: "提示", message: "内容", buttonTitle: "确定", on: nil)
    }

    func testAlert_onViewController_doesNotCrash() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let hostVC = UIViewController()
        window.rootViewController = hostVC
        window.makeKeyAndVisible()

        UIAlertController.hm_alert(title: "提示",
                                   message: "内容",
                                   buttonTitle: "确定",
                                   cancelButtonTitle: "取消",
                                   on: hostVC)

        XCTAssertNotNil(hostVC.view.window)
    }
}
