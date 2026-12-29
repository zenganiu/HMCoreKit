//
//  UIStoryboardExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIStoryboardExtensionTest: XCTestCase {

    // MARK: - hm_initViewController(name:vc:identifier:)

    func testInitViewController_missingStoryboard_returnsNil() {
        // storyboard 资源不存在时返回 nil，不再强转/抛异常
        let vc = UIStoryboard.hm_initViewController(name: "HMNotExistStoryboard",
                                                    vc: UIViewController.self)
        XCTAssertNil(vc)
    }

    func testInitViewController_missingStoryboardWithIdentifier_returnsNil() {
        let vc = UIStoryboard.hm_initViewController(name: "HMNotExistStoryboard",
                                                    vc: UIViewController.self,
                                                    identifier: "SomeIdentifier")
        XCTAssertNil(vc)
    }
}
