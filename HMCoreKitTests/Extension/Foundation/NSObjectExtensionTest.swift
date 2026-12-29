//
//  NSObjectExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

private final class HMObserverProbe: NSObject {
    var received = 0
}

final class NSObjectExtensionTest: XCTestCase {

    // MARK: - hm_className

    func testClassName_returnsNameWithoutModule() {
        XCTAssertEqual(HMObserverProbe.hm_className, "HMObserverProbe")
    }

    func testClassName_standardFoundationClass() {
        XCTAssertEqual(NSObject.hm_className, "NSObject")
    }

    // MARK: - hm_removeNotificationsObserver()

    func testRemoveNotificationsObserver_afterRemove_noLongerCalled() {
        let notificationName = Notification.Name("HMObserverProbeNotification")
        let observer = HMObserverProbe()
        NotificationCenter.default.addObserver(observer,
                                               selector: #selector(HMObserverProbe.increase),
                                               name: notificationName,
                                               object: nil)

        NotificationCenter.default.post(name: notificationName, object: nil)
        XCTAssertEqual(observer.received, 1)

        observer.hm_removeNotificationsObserver()
        NotificationCenter.default.post(name: notificationName, object: nil)
        XCTAssertEqual(observer.received, 1)
    }

    func testRemoveNotificationsObserver_withoutObserver_doesNotCrash() {
        let object = HMObserverProbe()
        object.hm_removeNotificationsObserver()
    }
}

private extension HMObserverProbe {
    @objc func increase() {
        received += 1
    }
}
