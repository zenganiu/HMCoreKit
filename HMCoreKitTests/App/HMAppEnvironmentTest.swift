//
//  HMAppEnvironmentTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class HMAppEnvironmentTest: XCTestCase {

    // MARK: - current

    func testCurrent_isDebugOnSimulator() {
        // 单元测试运行在模拟器上，固定判定为开发环境
        XCTAssertEqual(HMAppEnvironment.current, .debug)
    }

    // MARK: - isAppStore

    func testIsAppStore_falseInDebugEnvironment() {
        XCTAssertFalse(HMAppEnvironment.isAppStore)
    }

    func testIsAppStore_matchesCurrent() {
        XCTAssertEqual(HMAppEnvironment.isAppStore, HMAppEnvironment.current == .appStore)
    }

    // MARK: - Environment 枚举

    func testEnvironmentCasesAreDistinct() {
        XCTAssertNotEqual(HMAppEnvironment.Environment.debug, .testFlight)
        XCTAssertNotEqual(HMAppEnvironment.Environment.testFlight, .appStore)
        XCTAssertNotEqual(HMAppEnvironment.Environment.debug, .appStore)
    }
}
