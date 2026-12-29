//
//  UIViewGestrueTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

private final class HMGestureTarget: NSObject {
    var invokedCount = 0

    @objc func handleGesture() {
        invokedCount += 1
    }
}

final class UIViewGestrueTest: XCTestCase {

    // MARK: - hm_addTapGesture(tapNumber:target:action:)

    func testAddTapGesture_selector_addsRecognizerAndEnablesInteraction() {
        let view = UIView()
        view.isUserInteractionEnabled = false
        let target = HMGestureTarget()

        view.hm_addTapGesture(tapNumber: 2, target: target, action: #selector(HMGestureTarget.handleGesture))

        let tap = view.gestureRecognizers?.compactMap { $0 as? UITapGestureRecognizer }.first
        XCTAssertEqual(tap?.numberOfTapsRequired, 2)
        XCTAssertTrue(view.isUserInteractionEnabled)
    }

    // MARK: - hm_addTapGesture(tapNumber:action:)

    func testAddTapGesture_block_invokesAction() {
        let view = UIView()
        var received: UITapGestureRecognizer?
        view.hm_addTapGesture(tapNumber: 3) { received = $0 }

        let tap = view.gestureRecognizers?.compactMap { $0 as? BlockTap }.first
        XCTAssertEqual(tap?.numberOfTapsRequired, 3)
        tap?.didTap(tap!)
        XCTAssertNotNil(received)
    }

    // MARK: - hm_addSwipeGesture(direction:numberOfTouches:target:action:)

    func testAddSwipeGesture_selector_setsDirection() {
        let view = UIView()
        let target = HMGestureTarget()

        view.hm_addSwipeGesture(direction: .left, numberOfTouches: 2,
                                target: target, action: #selector(HMGestureTarget.handleGesture))

        let swipe = view.gestureRecognizers?.compactMap { $0 as? UISwipeGestureRecognizer }.first
        XCTAssertEqual(swipe?.direction, .left)
        XCTAssertEqual(swipe?.numberOfTouchesRequired, 2)
        XCTAssertTrue(view.isUserInteractionEnabled)
    }

    // MARK: - hm_addSwipeGesture(direction:numberOfTouches:action:)

    func testAddSwipeGesture_block_invokesAction() {
        let view = UIView()
        var invoked = false
        view.hm_addSwipeGesture(direction: .up, numberOfTouches: 2) { _ in invoked = true }

        let swipe = view.gestureRecognizers?.compactMap { $0 as? BlockSwipe }.first
        XCTAssertEqual(swipe?.direction, .up)
        XCTAssertEqual(swipe?.numberOfTouchesRequired, 2)
        swipe?.didSwipe(swipe!)
        XCTAssertTrue(invoked)
    }

    // MARK: - hm_addPanGesture(target:action:) / hm_addPanGesture(action:)

    func testAddPanGesture_selector() {
        let view = UIView()
        let target = HMGestureTarget()

        view.hm_addPanGesture(target: target, action: #selector(HMGestureTarget.handleGesture))

        XCTAssertNotNil(view.gestureRecognizers?.compactMap { $0 as? UIPanGestureRecognizer }.first)
        XCTAssertTrue(view.isUserInteractionEnabled)
    }

    func testAddPanGesture_block_invokesAction() {
        let view = UIView()
        var invoked = false
        view.hm_addPanGesture { _ in invoked = true }

        let pan = view.gestureRecognizers?.compactMap { $0 as? BlockPan }.first
        XCTAssertNotNil(pan)
        pan?.didPan(pan!)
        XCTAssertTrue(invoked)
    }

    // MARK: - hm_addPinchGesture(target:action:) / hm_addPinchGesture(action:)

    func testAddPinchGesture_selector() {
        let view = UIView()
        let target = HMGestureTarget()

        view.hm_addPinchGesture(target: target, action: #selector(HMGestureTarget.handleGesture))

        XCTAssertNotNil(view.gestureRecognizers?.compactMap { $0 as? UIPinchGestureRecognizer }.first)
        XCTAssertTrue(view.isUserInteractionEnabled)
    }

    func testAddPinchGesture_block_invokesAction() {
        let view = UIView()
        var invoked = false
        view.hm_addPinchGesture { _ in invoked = true }

        let pinch = view.gestureRecognizers?.compactMap { $0 as? BlockPinch }.first
        XCTAssertNotNil(pinch)
        pinch?.didPinch(pinch!)
        XCTAssertTrue(invoked)
    }

    // MARK: - hm_addLongPressGesture(target:action:) / hm_addLongPressGesture(action:)

    func testAddLongPressGesture_selector() {
        let view = UIView()
        let target = HMGestureTarget()

        view.hm_addLongPressGesture(target: target, action: #selector(HMGestureTarget.handleGesture))

        XCTAssertNotNil(view.gestureRecognizers?.compactMap { $0 as? UILongPressGestureRecognizer }.first)
        XCTAssertTrue(view.isUserInteractionEnabled)
    }

    func testAddLongPressGesture_block_usesTwoSecondDuration() {
        let view = UIView()
        var invoked = false
        view.hm_addLongPressGesture { _ in invoked = true }

        let longPress = view.gestureRecognizers?.compactMap { $0 as? BlockLongPress }.first
        XCTAssertEqual(longPress?.minimumPressDuration, 2)
        XCTAssertFalse(invoked)
    }

    // MARK: - 多个手势共存

    func testMultipleGestures_areAllAdded() {
        let view = UIView()
        let target = HMGestureTarget()

        view.hm_addTapGesture(target: target, action: #selector(HMGestureTarget.handleGesture))
        view.hm_addPanGesture(target: target, action: #selector(HMGestureTarget.handleGesture))

        XCTAssertEqual(view.gestureRecognizers?.count, 2)
    }
}
