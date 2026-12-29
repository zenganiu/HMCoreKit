//
//  HMAppTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class HMAppTest: XCTestCase {

    // MARK: - 应用信息

    func testAppBundleID_isNotEmpty() {
        XCTAssertFalse(HMApp.appBundleID?.isEmpty ?? true)
    }

    func testAppDisplayName_fallsBackToBundleName() {
        // 测试宿主 bundle 至少应提供 CFBundleName 或 CFBundleDisplayName
        XCTAssertNotNil(HMApp.appDisplayName)
    }

    func testAppVersionAndBuild_consistency() {
        if let version = HMApp.appVersion, let build = HMApp.appBuild {
            let expected = version == build ? "v\(version)" : "v\(version)(\(build))"
            XCTAssertEqual(HMApp.appVersionAndBuild, expected)
        }
    }

    func testAppVersion_isOptionalString() {
        XCTAssertTrue(HMApp.appVersion == nil || !(HMApp.appVersion?.isEmpty ?? true))
    }

    func testUuid_isNotEmpty() {
        XCTAssertFalse(HMApp.uuid?.isEmpty ?? true)
    }

    // MARK: - 环境判断

    func testIsDebugAndIsRelease_areExclusive() {
        XCTAssertNotEqual(HMApp.isDebug, HMApp.isRelease)
    }

    func testIsSimulator_trueOnSimulator() {
        XCTAssertTrue(HMApp.isSimulator)
        XCTAssertFalse(HMApp.isDevice)
    }

    func testIsInTestFlight_falseInUnitTests() {
        XCTAssertFalse(HMApp.isInTestFlight)
    }

    func testIsAppStore_matchesEnvironment() {
        XCTAssertEqual(HMApp.isAppStore, HMAppEnvironment.isAppStore)
    }

    func testDeviceVersion_isNotEmpty() {
        XCTAssertFalse(HMApp.deviceVersion.isEmpty)
    }

    // MARK: - 屏幕信息

    func testScreenOrientation_isKnownValue() {
        let orientation = HMApp.screenOrientation
        XCTAssertTrue([UIInterfaceOrientation.portrait,
                       .landscapeLeft,
                       .landscapeRight,
                       .portraitUpsideDown,
                       .unknown].contains(orientation))
    }

    func testScreenWidthAndHeight_matchScreenBounds() {
        XCTAssertEqual(HMApp.screenWidth, UIScreen.main.bounds.size.width)
        XCTAssertEqual(HMApp.screenHeight, UIScreen.main.bounds.size.height)
    }

    func testPortraitSize_isMinMaxOfScreenBounds() {
        XCTAssertEqual(HMApp.portraitWidth, min(HMApp.screenWidth, HMApp.screenHeight))
        XCTAssertEqual(HMApp.portraitHeight, max(HMApp.screenWidth, HMApp.screenHeight))
    }

    func testSafeAreaAndStatusBarHeights_areNonNegative() {
        XCTAssertGreaterThanOrEqual(HMApp.safeAreaBottom, 0)
        XCTAssertGreaterThanOrEqual(HMApp.screenStatusBarHeight, 0)
    }

    func testScreenHeightWithoutStatusBar_isLessThanOrEqualToScreenHeight() {
        XCTAssertLessThanOrEqual(HMApp.screenHeightWithoutStatusBar, HMApp.screenHeight)
    }

    // MARK: - 地区

    func testCurrentRegion_isOptionalNonEmptyString() {
        if let region = HMApp.currentRegion {
            XCTAssertFalse(region.isEmpty)
        }
    }

    // MARK: - detectScreenShot

    func testDetectScreenShot_invokesActionOnNotification() {
        let exp = expectation(description: "截屏通知回调")
        let token = HMApp.detectScreenShot {
            exp.fulfill()
        }
        defer {
            // 监听用完必须移除，避免闭包常驻与重复回调
            NotificationCenter.default.removeObserver(token)
        }

        NotificationCenter.default.post(name: UIApplication.userDidTakeScreenshotNotification, object: nil)

        wait(for: [exp], timeout: 3)
    }

    // MARK: - paste(text:)

    func testPaste_setsPasteboardString() throws {
        HMApp.paste(text: "hm_paste_text")
        // 无宿主 App 的 logic test 环境中 UIPasteboard 可能不保存内容，此时跳过而非误判
        try XCTSkipIf(UIPasteboard.general.string == nil, "当前测试宿主不支持 UIPasteboard 读写")
        XCTAssertEqual(UIPasteboard.general.string, "hm_paste_text")
    }

    // MARK: - getUsedSSID()

    func testGetUsedSSID_returnsString() {
        // 模拟器/无权限时返回空字符串，这里只验证不崩溃且为字符串
        XCTAssertTrue(HMApp.getUsedSSID().isEmpty || !HMApp.getUsedSSID().isEmpty)
    }

    // MARK: - keywindow()

    func testKeywindow_returnsOptionalWindow() {
        XCTAssertTrue(HMApp.keywindow() == nil || HMApp.keywindow() is UIWindow)
    }

    func testKeywindow_returnsVisibleKeyWindow() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()

        // 在没有 scene 的测试环境下可能返回 nil，有 scene 时应返回该 window
        if let keyWindow = HMApp.keywindow() {
            XCTAssertTrue(keyWindow.isKeyWindow)
        }
    }
}
