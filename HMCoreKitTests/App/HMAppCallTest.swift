//
//  HMAppCallTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class HMAppCallTest: XCTestCase {

    // MARK: - HMApp.call

    func testCall_emptyPhoneNumber_returnsFalse() {
        let exp = expectation(description: "空号码回调")
        HMApp.call(phoneNum: "") { success in
            XCTAssertFalse(success)
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
    }

    func testCall_nonNumericPhoneNumber_returnsFalse() {
        // 清理后为空，不应真正唤起拨号
        let exp = expectation(description: "非数字号码回调")
        HMApp.call(phoneNum: "no-number") { success in
            XCTAssertFalse(success)
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
    }

    func testCall_whitespaceAndSymbolsOnly_returnsFalse() {
        let exp = expectation(description: "符号号码回调")
        HMApp.call(phoneNum: " - ( ) ") { success in
            XCTAssertFalse(success)
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
    }
}