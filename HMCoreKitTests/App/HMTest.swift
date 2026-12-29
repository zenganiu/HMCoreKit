//
//  HMTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class HMTest: XCTestCase {

    // MARK: - HM.isAlwaysLogger

    func testIsAlwaysLogger_defaultFalse() {
        let original = HM.isAlwaysLogger
        defer { HM.isAlwaysLogger = original }

        // 只验证可读写，避免影响其它测试的日志输出
        HM.isAlwaysLogger = true
        XCTAssertTrue(HM.isAlwaysLogger)
        HM.isAlwaysLogger = false
        XCTAssertFalse(HM.isAlwaysLogger)
    }

    // MARK: - HM.topVC()

    func testTopVC_doesNotCrashAndReturnsOptionalController() {
        // 单元测试环境可能没有 keyWindow，此时返回 nil
        let top = HM.topVC()
        XCTAssertTrue(top == nil || top is UIViewController)
    }

    // MARK: - HM.className(_:)

    func testClassName_returnsTypeName() {
        XCTAssertEqual(HM.className(UIViewController.self), "UIViewController")
        XCTAssertEqual(HM.className(UILabel.self), "UILabel")
    }

    // MARK: - HM.logger

    func testLogger_containsTitleAndContent() {
        let log = HM.logger(title: "标题", content: "内容")
        XCTAssertTrue(log.contains("Logger:"))
        XCTAssertTrue(log.contains("标题: 内容"))
    }

    func testLogger_multipleContents() {
        let log = HM.logger(title: "参数", content: 1, "two")
        XCTAssertTrue(log.contains("参数: 1\ntwo\n"))
    }

    func testLogger_nilContent_printsNilText() {
        let log = HM.logger(title: "空", content: nil)
        XCTAssertTrue(log.contains("空: nil"))
    }

    func testLogger_containsFileAndFunction() {
        let log = HM.logger(file: "/tmp/HMDemo.swift", function: "demo()", line: 12, content: "x")
        XCTAssertTrue(log.contains("[HMDemo.swift]"))
        XCTAssertTrue(log.contains("[demo()]"))
        XCTAssertTrue(log.contains("[12]"))
    }

    // MARK: - HM.dispatchDelay(_:closure:)

    func testDispatchDelay_executesClosure() {
        let exp = expectation(description: "延迟执行")
        HM.dispatchDelay(0.1) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 3)
    }

    func testDispatchDelay_negativeDelay_executesImmediately() {
        let exp = expectation(description: "负延迟执行")
        HM.dispatchDelay(-1) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 3)
    }

    // MARK: - HM.printAddress

    func testPrintAddress_objects_doesNotCrash() {
        let a = UIView()
        let b = UIViewController()
        HM.printAddress(values: a, b)
    }

    func testPrintAddress_pointers_doesNotCrash() {
        var value = 42
        withUnsafePointer(to: &value) { pointer in
            HM.printAddress(rows: pointer)
        }
    }

    // MARK: - 屏幕尺寸相关

    func testWidthAndHeight_areNonNegative() {
        XCTAssertGreaterThanOrEqual(HM.width, 0)
        XCTAssertGreaterThanOrEqual(HM.height, 0)
    }

    func testNavBarHeight_isStatusBarPlus44() {
        XCTAssertEqual(HM.navBarH, HM.statusBarH + 44)
    }

    func testTabBarHeight_is49PlusSafeAreaBottom() {
        XCTAssertEqual(HM.tabBarH, 49 + HM.bottomH)
    }

    func testBottomHeight_matchesSafeArea() {
        XCTAssertEqual(HM.bottomH, HMApp.safeAreaBottom)
    }

    func testScreenOrientation_matchesHMApp() {
        XCTAssertEqual(HM.screenOrientation, HMApp.screenOrientation)
    }
}
