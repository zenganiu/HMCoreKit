//
//  BlockBarButtonItemTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class BlockBarButtonItemTest: XCTestCase {

    // MARK: - init(title:style:action:)

    func testInitWithTitle_setsTitleStyleAndTargetAction() {
        let item = BlockBarButtonItem(title: "完成", style: .done, action: nil)

        XCTAssertEqual(item.title, "完成")
        XCTAssertEqual(item.style, .done)
        XCTAssertTrue(item.target === item)
        XCTAssertNotNil(item.action)
    }

    func testInitWithTitle_invokesAction() {
        var receivedTitle: String?
        let item = BlockBarButtonItem(title: "保存", style: .plain) { sender in
            receivedTitle = sender.title
        }

        item.target?.perform(item.action, with: item)

        XCTAssertEqual(receivedTitle, "保存")
    }

    // MARK: - init(image:style:action:)

    func testInitWithImage_setsImageAndStyle() {
        let image = UIImage(color: .red, size: CGSize(width: 2, height: 2))
        let item = BlockBarButtonItem(image: image, style: .plain, action: nil)

        XCTAssertTrue(item.image === image)
        XCTAssertEqual(item.style, .plain)
        XCTAssertTrue(item.target === item)
    }

    func testInitWithImage_invokesAction() {
        var invoked = false
        let image = UIImage(color: .blue, size: CGSize(width: 2, height: 2))
        let item = BlockBarButtonItem(image: image, style: .done) { _ in invoked = true }

        item.target?.perform(item.action, with: item)

        XCTAssertTrue(invoked)
    }

    func testInitWithNilAction_doesNotCrashOnTap() {
        let item = BlockBarButtonItem(title: "无", style: .plain, action: nil)
        item.target?.perform(item.action, with: item)
        XCTAssertEqual(item.title, "无")
    }
}
