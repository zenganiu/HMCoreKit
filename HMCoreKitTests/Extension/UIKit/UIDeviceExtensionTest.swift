//
//  UIDeviceExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIDeviceExtensionTest: XCTestCase {

    // MARK: - hm_forceRotateOrientation

    func testForceRotateOrientation_unknown_doesNothing() {
        // 不应崩溃、不应发起旋转请求
        UIDevice.current.hm_forceRotateOrientation(orientation: .unknown)
    }

    func testForceRotateOrientation_allOrientations_doesNotCrash() {
        let orientations: [UIInterfaceOrientation] = [
            .portrait,
            .portraitUpsideDown,
            .landscapeLeft,
            .landscapeRight,
        ]
        for orientation in orientations {
            UIDevice.current.hm_forceRotateOrientation(orientation: orientation)
        }
        let exp = expectation(description: "等待主线程处理旋转回调")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
    }

    // MARK: - 设备信息

    func testSystemName_andVersion_notEmpty() {
        XCTAssertFalse(UIDevice.hm_systemName().isEmpty)
        XCTAssertFalse(UIDevice.hm_systemVersion().isEmpty)
        XCTAssertFalse(UIDevice.hm_modelName.isEmpty)
    }

    func testIsPadAndIsPhone_areMutuallyExclusiveOnCurrentIdiom() {
        // 单元测试运行在 iPhone 模拟器或 iPad 模拟器上，二者互斥
        if UIDevice.hm_isPad() {
            XCTAssertFalse(UIDevice.hm_isPhone())
        } else {
            XCTAssertTrue(UIDevice.hm_isPhone() || UIDevice.current.userInterfaceIdiom == .mac)
        }
    }

    // MARK: - hm_deviceLanguage()

    func testDeviceLanguage_isNotEmpty() {
        XCTAssertFalse(UIDevice.hm_deviceLanguage().isEmpty)
    }

    // MARK: - hm_deviceName()

    func testDeviceName_isNotEmpty() {
        XCTAssertFalse(UIDevice.hm_deviceName().isEmpty)
    }

    // MARK: - hm_systemFloatVersion()

    func testSystemFloatVersion_isPositive() {
        XCTAssertGreaterThan(UIDevice.hm_systemFloatVersion(), 0)
    }

    // MARK: - hm_uuid()

    func testUuid_isNotEmpty() {
        let uuid = UIDevice.hm_uuid()
        XCTAssertNotNil(uuid)
        XCTAssertFalse(uuid?.isEmpty ?? true)
    }

    // MARK: - hm_modelName

    func testModelName_isNotEmpty() {
        XCTAssertFalse(UIDevice.hm_modelName.isEmpty)
    }
}