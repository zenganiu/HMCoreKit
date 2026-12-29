//
//  CalendarExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class CalendarExtensionTest: XCTestCase {

    private let calendar = Calendar(identifier: .gregorian)

    private func date(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12
        return calendar.date(from: components)!
    }

    // MARK: - hm_numberOfDaysInMonth(for:)

    func testNumberOfDaysInMonth_january() {
        XCTAssertEqual(calendar.hm_numberOfDaysInMonth(for: date(year: 2026, month: 1, day: 15)), 31)
    }

    func testNumberOfDaysInMonth_april() {
        XCTAssertEqual(calendar.hm_numberOfDaysInMonth(for: date(year: 2026, month: 4, day: 1)), 30)
    }

    func testNumberOfDaysInMonth_leapFebruary() {
        XCTAssertEqual(calendar.hm_numberOfDaysInMonth(for: date(year: 2024, month: 2, day: 1)), 29)
    }

    func testNumberOfDaysInMonth_nonLeapFebruary() {
        XCTAssertEqual(calendar.hm_numberOfDaysInMonth(for: date(year: 2026, month: 2, day: 1)), 28)
    }
}
