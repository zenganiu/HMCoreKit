//
//  Date.swift
//  HMCoreKit
//
//  Date 扩展：日历判断、日期分量读写、时间戳与格式化
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

/// DateFormatter 缓存池：创建成本高，列表等高频场景应复用
///
/// - Note: 缓存字典加锁保护；`DateFormatter` 本身在 iOS 7+ 线程安全，可共享实例
enum HMDateFormatterPool {
    private static var formatters: [String: DateFormatter] = [:]
    private static let lock = NSLock()

    /// 按格式和时区获取（或创建）缓存的 `DateFormatter`
    ///
    /// - Parameters:
    ///   - format: 日期格式字符串
    ///   - timeZone: 时区，`nil` 表示当前时区
    /// - Returns: 复用的 `DateFormatter` 实例，locale 固定为 `en_US_POSIX`
    static func formatter(format: String, timeZone: TimeZone? = nil) -> DateFormatter {
        let key = format + "|" + (timeZone?.identifier ?? "current")
        lock.lock()
        defer { lock.unlock() }
        if let cached = formatters[key] { return cached }
        let formatter = DateFormatter()
        // 固定格式必须用en_US_POSIX，避免用户地区/历法设置影响解析
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        if let timeZone = timeZone {
            formatter.timeZone = timeZone
        }
        formatters[key] = formatter
        return formatter
    }
}

public extension Date {
    // MARK: - 日历与时间判断

    /// 当前日历
    var hm_calendar: Calendar {
        // Workaround to segfault on corelibs foundation https://bugs.swift.org/browse/SR-10147
        return Calendar(identifier: Calendar.current.identifier)
    }

    /// 是否是将来的时间
    var hm_isFuture: Bool {
        return self > Date()
    }

    /// 是否是过去的时间
    var hm_isPast: Bool {
        return self < Date()
    }

    /// 是否是今天
    var hm_isToday: Bool {
        return hm_calendar.isDateInToday(self)
    }

    /// 是否是昨天
    var hm_isInYesterday: Bool {
        return hm_calendar.isDateInYesterday(self)
    }

    /// 是否是明天
    var hm_isInTomorrow: Bool {
        return hm_calendar.isDateInTomorrow(self)
    }

    /// 是否是周末
    var hm_isInWeekend: Bool {
        return hm_calendar.isDateInWeekend(self)
    }

    /// 是否是工作日（非周末）
    var hm_isWorkday: Bool {
        return !hm_calendar.isDateInWeekend(self)
    }

    /// 是否与当前时间在同一周
    var hm_isInCurrentWeek: Bool {
        return hm_calendar.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }

    /// 是否与当前时间在同一月
    var hm_isInCurrentMonth: Bool {
        return hm_calendar.isDate(self, equalTo: Date(), toGranularity: .month)
    }

    /// 是否与当前时间在同一年
    var hm_isInCurrentYear: Bool {
        return hm_calendar.isDate(self, equalTo: Date(), toGranularity: .year)
    }

    // MARK: - 格式化

    /// ISO 8601 格式字符串（GMT 时区，毫秒精度），例如 `"2017-01-12T14:51:29.574Z"`
    var hm_iso8601String: String {
        // https://github.com/justinmakaila/NSDate-ISO-8601/blob/master/NSDateISO8601.swift
        let dateFormatter = HMDateFormatterPool.formatter(format: "yyyy-MM-dd'T'HH:mm:ss.SSS",
                                                          timeZone: TimeZone(abbreviation: "GMT"))
        return dateFormatter.string(from: self).appending("Z")
    }

    // MARK: - 日期分量（只读）

    /// 纪元（公元为 1，公元前为 0）
    var hm_era: Int {
        return Calendar.current.component(Calendar.Component.era, from: self)
    }

    /// 季度（1～4）
    var hm_quarter: Int {
        let month = Double(hm_calendar.component(.month, from: self))
        let numberOfMonths = Double(hm_calendar.monthSymbols.count)
        let numberOfMonthsInQuarter = numberOfMonths / 4
        return Int(ceil(month / numberOfMonthsInQuarter))
    }

    /// 星期几（1 表示周日，2 表示周一，以此类推）
    var hm_weekday: Int {
        return hm_calendar.component(.weekday, from: self)
    }

    // MARK: - 日期分量（可读写）

    /// 年份（可读写）
    ///
    /// - Note: 设置时按差值加减年份，小于等于 0 的值会被忽略
    var hm_year: Int {
        get {
            return hm_calendar.component(.year, from: self)
        }
        set {
            guard newValue > 0 else { return }
            let currentYear = hm_calendar.component(.year, from: self)
            let yearsToAdd = newValue - currentYear
            if let date = hm_calendar.date(byAdding: .year, value: yearsToAdd, to: self) {
                self = date
            }
        }
    }

    /// 月份，1～12（可读写，超出合法范围的值会被忽略）
    var hm_month: Int {
        get {
            return hm_calendar.component(.month, from: self)
        }
        set {
            let allowedRange = hm_calendar.range(of: .month, in: .year, for: self)!
            guard allowedRange.contains(newValue) else { return }
            let currentMonth = hm_calendar.component(.month, from: self)
            let monthsToAdd = newValue - currentMonth
            if let date = hm_calendar.date(byAdding: .month, value: monthsToAdd, to: self) {
                self = date
            }
        }
    }

    /// 日（可读写，超出当月合法范围的值会被忽略）
    var hm_day: Int {
        get {
            return hm_calendar.component(.day, from: self)
        }
        set {
            let allowedRange = hm_calendar.range(of: .day, in: .month, for: self)!
            guard allowedRange.contains(newValue) else { return }
            let currentDay = hm_calendar.component(.day, from: self)
            let daysToAdd = newValue - currentDay
            if let date = hm_calendar.date(byAdding: .day, value: daysToAdd, to: self) {
                self = date
            }
        }
    }

    /// 小时，0～23（可读写，超出合法范围的值会被忽略）
    var hm_hour: Int {
        get {
            return hm_calendar.component(.hour, from: self)
        }
        set {
            let allowedRange = hm_calendar.range(of: .hour, in: .day, for: self)!
            guard allowedRange.contains(newValue) else { return }
            let currentHour = hm_calendar.component(.hour, from: self)
            let hoursToAdd = newValue - currentHour
            if let date = hm_calendar.date(byAdding: .hour, value: hoursToAdd, to: self) {
                self = date
            }
        }
    }

    /// 分钟，0～59（可读写，超出合法范围的值会被忽略）
    var hm_minute: Int {
        get {
            return hm_calendar.component(.minute, from: self)
        }
        set {
            let allowedRange = hm_calendar.range(of: .minute, in: .hour, for: self)!
            guard allowedRange.contains(newValue) else { return }
            let currentMinutes = hm_calendar.component(.minute, from: self)
            let minutesToAdd = newValue - currentMinutes
            if let date = hm_calendar.date(byAdding: .minute, value: minutesToAdd, to: self) {
                self = date
            }
        }
    }

    /// 秒，0～59（可读写，超出合法范围的值会被忽略）
    var hm_second: Int {
        get {
            return hm_calendar.component(.second, from: self)
        }
        set {
            let allowedRange = hm_calendar.range(of: .second, in: .minute, for: self)!
            guard allowedRange.contains(newValue) else { return }
            let currentSeconds = hm_calendar.component(.second, from: self)
            let secondsToAdd = newValue - currentSeconds
            if let date = hm_calendar.date(byAdding: .second, value: secondsToAdd, to: self) {
                self = date
            }
        }
    }

    /// 纳秒分量（可读写）
    ///
    /// - Note: `Date` 内部以 Double 秒存储，纳秒存在约百纳秒级的精度误差，比较时建议使用容差
    var hm_nanosecond: Int {
        get {
            return hm_calendar.component(.nanosecond, from: self)
        }
        set {
            let allowedRange = hm_calendar.range(of: .nanosecond, in: .second, for: self)!
            guard allowedRange.contains(newValue) else { return }
            let currentNanoseconds = hm_calendar.component(.nanosecond, from: self)
            let nanosecondsToAdd = newValue - currentNanoseconds
            if let date = hm_calendar.date(byAdding: .nanosecond, value: nanosecondsToAdd, to: self) {
                self = date
            }
        }
    }

    /// 毫秒分量，0～999（可读写，超出合法范围的值会被忽略）
    var hm_millisecond: Int {
        get {
            return hm_calendar.component(.nanosecond, from: self) / 1000000
        }
        set {
            let nanoSeconds = newValue * 1000000
            let allowedRange = hm_calendar.range(of: .nanosecond, in: .second, for: self)!
            guard allowedRange.contains(nanoSeconds) else { return }
            if let date = hm_calendar.date(bySetting: .nanosecond, value: nanoSeconds, of: self) {
                self = date
            }
        }
    }

    // MARK: - 时间偏移

    /// 按指定分量偏移时间，偏移失败时返回原时间
    ///
    /// - Parameters:
    ///   - component: 日历分量（年、月、日、时、分、秒等）
    ///   - value: 偏移量，可为负数
    /// - Returns: 偏移后的新时间
    func hm_changing(_ component: Calendar.Component, value: Int) -> Date {
        return hm_calendar.date(byAdding: component, value: value, to: self) ?? self
    }
}

public extension Date {
    // MARK: - 格式化与时间戳

    /// 按指定格式转换为字符串
    ///
    /// - Parameter format: 日期格式，默认 `"yyyy-MM-dd HH:mm:ss"`
    /// - Important: 日历年用 `yyyy`，不要用 `YYYY`（周年份，跨年会出错）
    /// - Returns: 格式化后的字符串
    func hm_toString(format: String = "yyyy-MM-dd HH:mm:ss") -> String {
        return HMDateFormatterPool.formatter(format: format).string(from: self)
    }

    /// 毫秒级时间戳（1970 年之前的日期返回 0）
    func hm_milliStamp() -> UInt64 {
        return UInt64(max(0, self.timeIntervalSince1970 * 1000))
    }

    /// 秒级时间戳（1970 年之前的日期返回 0）
    func hm_timeStamp() -> UInt64 {
        return UInt64(max(0, self.timeIntervalSince1970))
    }

    // MARK: - 时间偏移与分量修改

    /// 按指定分量偏移时间，偏移失败时返回原时间
    ///
    /// - Parameters:
    ///   - component: 日历分量
    ///   - value: 偏移量，可为负数
    /// - Returns: 偏移后的新时间
    func hm_adding(_ component: Calendar.Component, value: Int) -> Date {
        return self.hm_calendar.date(byAdding: component, value: value, to: self) ?? self
    }

    /// 将指定分量修改为目标值（与 ``hm_adding(_:value:)`` 的相对偏移不同，这里是绝对赋值）
    ///
    /// ```swift
    /// let date = Date() // "Jan 12, 2017, 7:07 PM"
    /// date.hm_changingOrNil(.minute, value: 10) // "Jan 12, 2017, 7:10 PM"
    /// date.hm_changingOrNil(.year, value: 2000) // "Jan 12, 2000, 7:07 PM"
    /// ```
    ///
    /// - Parameters:
    ///   - component: 日历分量
    ///   - value: 目标值，超出该分量合法范围时返回 `nil`
    /// - Returns: 修改后的新时间；目标值非法或修改失败时返回 `nil`
    func hm_changingOrNil(_ component: Calendar.Component, value: Int) -> Date? {
        switch component {
        case .nanosecond:
            let allowedRange = self.hm_calendar.range(of: .nanosecond, in: .second, for: self)!
            guard allowedRange.contains(value) else { return nil }
            let currentNanoseconds = self.hm_calendar.component(.nanosecond, from: self)
            let nanosecondsToAdd = value - currentNanoseconds
            return self.hm_calendar.date(byAdding: .nanosecond, value: nanosecondsToAdd, to: self)
        case .second:
            let allowedRange = self.hm_calendar.range(of: .second, in: .minute, for: self)!
            guard allowedRange.contains(value) else { return nil }
            let currentSeconds = self.hm_calendar.component(.second, from: self)
            let secondsToAdd = value - currentSeconds
            return self.hm_calendar.date(byAdding: .second, value: secondsToAdd, to: self)
        case .minute:
            let allowedRange = self.hm_calendar.range(of: .minute, in: .hour, for: self)!
            guard allowedRange.contains(value) else { return nil }
            let currentMinutes = self.hm_calendar.component(.minute, from: self)
            let minutesToAdd = value - currentMinutes
            return self.hm_calendar.date(byAdding: .minute, value: minutesToAdd, to: self)
        case .hour:
            let allowedRange = self.hm_calendar.range(of: .hour, in: .day, for: self)!
            guard allowedRange.contains(value) else { return nil }
            let currentHour = self.hm_calendar.component(.hour, from: self)
            let hoursToAdd = value - currentHour
            return self.hm_calendar.date(byAdding: .hour, value: hoursToAdd, to: self)
        case .day:
            let allowedRange = self.hm_calendar.range(of: .day, in: .month, for: self)!
            guard allowedRange.contains(value) else { return nil }
            let currentDay = self.hm_calendar.component(.day, from: self)
            let daysToAdd = value - currentDay
            return self.hm_calendar.date(byAdding: .day, value: daysToAdd, to: self)
        case .month:
            let allowedRange = self.hm_calendar.range(of: .month, in: .year, for: self)!
            guard allowedRange.contains(value) else { return nil }
            let currentMonth = self.hm_calendar.component(.month, from: self)
            let monthsToAdd = value - currentMonth
            return self.hm_calendar.date(byAdding: .month, value: monthsToAdd, to: self)
        case .year:
            guard value > 0 else { return nil }
            let currentYear = self.hm_calendar.component(.year, from: self)
            let yearsToAdd = value - currentYear
            return self.hm_calendar.date(byAdding: .year, value: yearsToAdd, to: self)
        default:
            return self.hm_calendar.date(bySetting: component, value: value, of: self)
        }
    }
}
