//
//  DateExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class DateExtensionTest: XCTestCase {

    private let calendar = Calendar.current

    /// 构造一个确定的时间点（使用当前日历与当前时区，与实现保持一致）
    private func makeDate(year: Int = 2026,
                          month: Int = 6,
                          day: Int = 15,
                          hour: Int = 10,
                          minute: Int = 30,
                          second: Int = 20) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second
        return calendar.date(from: components)!
    }

    // MARK: - hm_calendar

    func testCalendar_matchesCurrentIdentifier() {
        XCTAssertEqual(makeDate().hm_calendar.identifier, Calendar.current.identifier)
    }

    // MARK: - hm_isFuture / hm_isPast

    func testIsFuture_tomorrow() {
        XCTAssertTrue(Date().hm_adding(.day, value: 1).hm_isFuture)
        XCTAssertFalse(Date().hm_adding(.day, value: 1).hm_isPast)
    }

    func testIsPast_yesterday() {
        XCTAssertTrue(Date().hm_adding(.day, value: -1).hm_isPast)
        XCTAssertFalse(Date().hm_adding(.day, value: -1).hm_isFuture)
    }

    // MARK: - hm_isToday / hm_isInYesterday / hm_isInTomorrow

    func testIsToday_now() {
        XCTAssertTrue(Date().hm_isToday)
    }

    func testIsToday_yesterdayIsFalse() {
        XCTAssertFalse(Date().hm_adding(.day, value: -1).hm_isToday)
    }

    func testIsInYesterday_yesterday() {
        XCTAssertTrue(Date().hm_adding(.day, value: -1).hm_isInYesterday)
        XCTAssertFalse(Date().hm_isInYesterday)
    }

    func testIsInTomorrow_tomorrow() {
        XCTAssertTrue(Date().hm_adding(.day, value: 1).hm_isInTomorrow)
        XCTAssertFalse(Date().hm_isInTomorrow)
    }

    // MARK: - hm_isInWeekend / hm_isWorkday

    func testIsInWeekend_saturdayIsTrue() {
        let saturday = try! XCTUnwrap(makeDate().hm_changingOrNil(.weekday, value: 7))
        XCTAssertTrue(saturday.hm_isInWeekend)
        XCTAssertFalse(saturday.hm_isWorkday)
    }

    func testIsWorkday_mondayIsTrue() {
        let monday = try! XCTUnwrap(makeDate().hm_changingOrNil(.weekday, value: 2))
        XCTAssertTrue(monday.hm_isWorkday)
        XCTAssertFalse(monday.hm_isInWeekend)
    }

    // MARK: - hm_isInCurrentWeek / hm_isInCurrentMonth / hm_isInCurrentYear

    func testIsInCurrentWeek_now() {
        XCTAssertTrue(Date().hm_isInCurrentWeek)
    }

    func testIsInCurrentWeek_lastYearIsFalse() {
        XCTAssertFalse(Date().hm_adding(.weekOfYear, value: -60).hm_isInCurrentWeek)
    }

    func testIsInCurrentMonth_now() {
        XCTAssertTrue(Date().hm_isInCurrentMonth)
    }

    func testIsInCurrentMonth_previousMonthIsFalse() {
        XCTAssertFalse(Date().hm_adding(.month, value: -1).hm_isInCurrentMonth)
    }

    func testIsInCurrentYear_now() {
        XCTAssertTrue(Date().hm_isInCurrentYear)
    }

    func testIsInCurrentYear_lastYearIsFalse() {
        XCTAssertFalse(Date().hm_adding(.year, value: -1).hm_isInCurrentYear)
    }

    // MARK: - hm_iso8601String

    func testIso8601String_format() {
        let string = Date(timeIntervalSince1970: 0).hm_iso8601String
        XCTAssertEqual(string, "1970-01-01T00:00:00.000Z")
    }

    func testIso8601String_hasZuluSuffix() {
        XCTAssertTrue(makeDate().hm_iso8601String.hasSuffix("Z"))
    }

    // MARK: - hm_era / hm_quarter

    func testEra_isCurrentEra() {
        XCTAssertEqual(makeDate().hm_era, 1)
    }

    func testQuarter_eachQuarter() {
        XCTAssertEqual(makeDate(month: 1).hm_quarter, 1)
        XCTAssertEqual(makeDate(month: 3).hm_quarter, 1)
        XCTAssertEqual(makeDate(month: 4).hm_quarter, 2)
        XCTAssertEqual(makeDate(month: 7).hm_quarter, 3)
        XCTAssertEqual(makeDate(month: 12).hm_quarter, 4)
    }

    // MARK: - hm_year

    func testYear_get() {
        XCTAssertEqual(makeDate(year: 2026).hm_year, 2026)
    }

    func testYear_set() {
        var date = makeDate(year: 2026)
        date.hm_year = 2000
        XCTAssertEqual(date.hm_year, 2000)
    }

    func testYear_setNonPositive_keepsOriginal() {
        var date = makeDate(year: 2026)
        date.hm_year = 0
        XCTAssertEqual(date.hm_year, 2026)
    }

    // MARK: - hm_month

    func testMonth_get() {
        XCTAssertEqual(makeDate(month: 6).hm_month, 6)
    }

    func testMonth_set() {
        var date = makeDate(month: 6)
        date.hm_month = 2
        XCTAssertEqual(date.hm_month, 2)
    }

    func testMonth_setOutOfRange_keepsOriginal() {
        var date = makeDate(month: 6)
        date.hm_month = 13
        XCTAssertEqual(date.hm_month, 6)
    }

    // MARK: - hm_day

    func testDay_get() {
        XCTAssertEqual(makeDate(day: 15).hm_day, 15)
    }

    func testDay_set() {
        var date = makeDate(day: 15)
        date.hm_day = 3
        XCTAssertEqual(date.hm_day, 3)
    }

    func testDay_setOutOfRange_keepsOriginal() {
        var date = makeDate(month: 4, day: 10)
        date.hm_day = 31
        XCTAssertEqual(date.hm_day, 10)
    }

    // MARK: - hm_weekday

    func testWeekday_sundayIsOne() {
        let sunday = try! XCTUnwrap(makeDate().hm_changingOrNil(.weekday, value: 1))
        XCTAssertEqual(sunday.hm_weekday, 1)
    }

    func testWeekday_saturdayIsSeven() {
        let saturday = try! XCTUnwrap(makeDate().hm_changingOrNil(.weekday, value: 7))
        XCTAssertEqual(saturday.hm_weekday, 7)
    }

    // MARK: - hm_hour / hm_minute / hm_second

    func testHour_getAndSet() {
        var date = makeDate(hour: 10)
        XCTAssertEqual(date.hm_hour, 10)
        date.hm_hour = 23
        XCTAssertEqual(date.hm_hour, 23)
    }

    func testHour_setOutOfRange_keepsOriginal() {
        var date = makeDate(hour: 10)
        date.hm_hour = 24
        XCTAssertEqual(date.hm_hour, 10)
    }

    func testMinute_getAndSet() {
        var date = makeDate(minute: 30)
        XCTAssertEqual(date.hm_minute, 30)
        date.hm_minute = 5
        XCTAssertEqual(date.hm_minute, 5)
    }

    func testMinute_setOutOfRange_keepsOriginal() {
        var date = makeDate(minute: 30)
        date.hm_minute = 60
        XCTAssertEqual(date.hm_minute, 30)
    }

    func testSecond_getAndSet() {
        var date = makeDate(second: 20)
        XCTAssertEqual(date.hm_second, 20)
        date.hm_second = 45
        XCTAssertEqual(date.hm_second, 45)
    }

    func testSecond_setOutOfRange_keepsOriginal() {
        var date = makeDate(second: 20)
        date.hm_second = 60
        XCTAssertEqual(date.hm_second, 20)
    }

    // MARK: - hm_nanosecond / hm_millisecond

    func testNanosecond_setAndGet() {
        var date = makeDate()
        date.hm_nanosecond = 123_456_789
        // Date 以 Double 秒存储，当前时间戳下精度约 0.24µs，纳秒分量存在数百 ns 的量化误差
        XCTAssertEqual(date.hm_nanosecond, 123_456_789, accuracy: 1000)
    }

    func testNanosecond_setOutOfRange_keepsOriginal() {
        var date = makeDate()
        let original = date.hm_nanosecond
        date.hm_nanosecond = -1
        XCTAssertEqual(date.hm_nanosecond, original)
    }

    func testMillisecond_setAndGet() {
        var date = makeDate()
        date.hm_millisecond = 250
        XCTAssertEqual(date.hm_millisecond, 250, accuracy: 1)
    }

    func testMillisecond_outOfRangeKeepsOriginal() {
        var date = makeDate()
        let original = date.hm_millisecond
        date.hm_millisecond = 5000
        XCTAssertEqual(date.hm_millisecond, original, accuracy: 1)
    }

    // MARK: - hm_changing(_:value:)

    func testChanging_addsDays() {
        let date = makeDate()
        XCTAssertEqual(date.hm_changing(.day, value: 2), date.hm_adding(.day, value: 2))
        XCTAssertEqual(date.hm_changing(.day, value: 2).hm_day, 17)
    }

    // MARK: - hm_toString(format:)

    func testToString_defaultFormat() {
        let date = makeDate(year: 2026, month: 6, day: 15, hour: 10, minute: 30, second: 20)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        XCTAssertEqual(date.hm_toString(), formatter.string(from: date))
    }

    func testToString_customFormat() {
        let date = makeDate(year: 2026, month: 6, day: 15)
        XCTAssertEqual(date.hm_toString(format: "yyyy/MM/dd"), "2026/06/15")
    }

    // MARK: - hm_milliStamp() / hm_timeStamp()

    func testMilliStamp() {
        XCTAssertEqual(Date(timeIntervalSince1970: 1000).hm_milliStamp(), 1_000_000)
    }

    func testMilliStamp_before1970_returnsZero() {
        XCTAssertEqual(Date(timeIntervalSince1970: -1000).hm_milliStamp(), 0)
    }

    func testTimeStamp() {
        XCTAssertEqual(Date(timeIntervalSince1970: 1000).hm_timeStamp(), 1000)
    }

    func testTimeStamp_before1970_returnsZero() {
        XCTAssertEqual(Date(timeIntervalSince1970: -1).hm_timeStamp(), 0)
    }

    // MARK: - hm_adding(_:value:)

    func testAdding_days() {
        let date = makeDate(day: 15)
        XCTAssertEqual(date.hm_adding(.day, value: 5).hm_day, 20)
    }

    func testAdding_months() {
        let date = makeDate(month: 6)
        XCTAssertEqual(date.hm_adding(.month, value: 3).hm_month, 9)
    }

    // MARK: - hm_changingOrNil(_:value:)

    func testChangingOrNil_minute() {
        let date = makeDate(minute: 30)
        let changed = date.hm_changingOrNil(.minute, value: 10)
        XCTAssertEqual(changed?.hm_minute, 10)
    }

    func testChangingOrNil_invalidMinute_returnsNil() {
        XCTAssertNil(makeDate().hm_changingOrNil(.minute, value: 60))
    }

    func testChangingOrNil_invalidSecond_returnsNil() {
        XCTAssertNil(makeDate().hm_changingOrNil(.second, value: 61))
    }

    func testChangingOrNil_invalidHour_returnsNil() {
        XCTAssertNil(makeDate().hm_changingOrNil(.hour, value: 24))
    }

    func testChangingOrNil_invalidDay_returnsNil() {
        XCTAssertNil(makeDate(month: 4).hm_changingOrNil(.day, value: 31))
    }

    func testChangingOrNil_invalidMonth_returnsNil() {
        XCTAssertNil(makeDate().hm_changingOrNil(.month, value: 13))
    }

    func testChangingOrNil_invalidYear_returnsNil() {
        XCTAssertNil(makeDate().hm_changingOrNil(.year, value: 0))
    }

    func testChangingOrNil_year() {
        XCTAssertEqual(makeDate().hm_changingOrNil(.year, value: 2000)?.hm_year, 2000)
    }

    func testChangingOrNil_nanosecond() {
        let date = makeDate()
        XCTAssertNotNil(date.hm_changingOrNil(.nanosecond, value: 500_000_000))
        XCTAssertNil(date.hm_changingOrNil(.nanosecond, value: 1_000_000_000))
    }

    func testChangingOrNil_otherComponent_usesBySetting() {
        // .weekday 走 default 分支，调用 date(bySetting:value:of:)
        XCTAssertNotNil(makeDate().hm_changingOrNil(.weekday, value: 2))
    }
}
