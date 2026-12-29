//
//  UIScrollViewExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIScrollViewExtensionTest: XCTestCase {

    // MARK: - hm_snapshot

    func testSnapshot_returnsImageMatchingContentSize() throws {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
        scrollView.contentSize = CGSize(width: 120, height: 60)

        let image = try XCTUnwrap(scrollView.hm_snapshot)

        XCTAssertEqual(image.size, CGSize(width: 120, height: 60))
    }

    func testSnapshot_restoresOriginalFrame() {
        let scrollView = UIScrollView(frame: CGRect(x: 10, y: 20, width: 100, height: 50))
        scrollView.contentSize = CGSize(width: 300, height: 400)

        _ = scrollView.hm_snapshot

        XCTAssertEqual(scrollView.frame, CGRect(x: 10, y: 20, width: 100, height: 50))
    }

    func testSnapshot_zeroContentSize_doesNotCrash() {
        let scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
        scrollView.contentSize = .zero

        _ = scrollView.hm_snapshot

        XCTAssertEqual(scrollView.contentSize, .zero)
    }
}
