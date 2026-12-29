//
//  UIWindowExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIWindowExtensionTest: XCTestCase {

    // MARK: - hm_switchRootVC(rootVC:options:completion:)

    func testSwitchRootVC_replacesRootViewController() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let oldVC = UIViewController()
        window.rootViewController = oldVC
        let newVC = UIViewController()

        window.hm_switchRootVC(rootVC: newVC)

        XCTAssertTrue(window.rootViewController === newVC)
    }

    func testSwitchRootVC_doesNotModifyModalTransitionStyle() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let newVC = UIViewController()

        window.hm_switchRootVC(rootVC: newVC, options: .transitionCrossDissolve)

        // 切换根控制器不应附带修改 modalTransitionStyle（保持系统默认值）
        XCTAssertEqual(newVC.modalTransitionStyle, .coverVertical)
    }

    func testSwitchRootVC_customOptions_replacesRootViewController() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        let target = UIViewController()

        window.hm_switchRootVC(rootVC: target, options: .curveEaseInOut)

        XCTAssertTrue(window.rootViewController === target)
    }
}
