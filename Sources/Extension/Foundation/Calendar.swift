//
//  Calendar.swift
//  HMCoreKit
//
//  Calendar 扩展：日期所在月的天数（实现参考 SwifterSwift）
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

public extension Calendar {
    /// 指定日期所在月份的天数
    ///
    /// ```swift
    /// let date = Date() // 2017-01-12
    /// Calendar.current.hm_numberOfDaysInMonth(for: date) // 31
    /// ```
    ///
    /// - Parameter date: 用于计算所在月天数的日期
    /// - Returns: 该日期所在月份的天数（28～31）
    func hm_numberOfDaysInMonth(for date: Date) -> Int {
        return self.range(of: .day, in: .month, for: date)!.count
    }
}
