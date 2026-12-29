//
//  Array.swift
//  HMCoreKit
//
//  Array 扩展：安全存取、集合运算与去重
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

public extension Array {
    // MARK: - 安全存取

    /// 安全获取前 `count` 个元素组成的子数组
    ///
    /// - Parameter count: 需要的元素个数
    /// - Returns: 子数组；`count <= 0` 时返回空数组，超过元素总数时返回全部元素
    func hm_safeGet(count: Int) -> Array {
        guard count > 0 else { return [] }
        if count < self.count { return Array(self[0 ..< count]) }
        return Array(self)
    }

    /// 按索引安全获取元素
    ///
    /// - Parameter index: 索引
    /// - Returns: 对应元素；索引越界或为负时返回 `nil`
    func hm_safeGet(at index: Int) -> Element? {
        guard index >= 0 && index < count else { return nil }
        return self[index]
    }

    /// 按索引安全删除元素
    ///
    /// - Parameter index: 索引
    /// - Returns: 被删除的元素；索引越界或为负时不做修改并返回 `nil`
    @discardableResult
    mutating func hm_safeRemove(at index: Int) -> Element? {
        if index >= 0, index < count {
            return remove(at: index)
        }
        return nil
    }

    // MARK: - 随机元素

    /// 随机获取一个元素
    ///
    /// - Returns: 随机元素；空数组返回 `nil`
    func hm_random() -> Element? {
        guard count > 0 else { return nil }
        let index = Int(arc4random_uniform(UInt32(count)))
        return self[index]
    }
}

public extension Array where Element: Equatable {
    // MARK: - 集合运算

    /// 差集：返回只存在于当前数组、不存在于任何参数数组中的元素
    ///
    /// ```swift
    /// [1, 2, 3].hm_difference([2, 3]) // [1]
    /// ```
    ///
    /// - Parameter values: 需要排除的一个或多个数组
    /// - Returns: 差集数组，保持原有顺序
    func hm_difference(_ values: [Element]...) -> [Element] {
        var result = [Element]()
        elements: for element in self {
            for value in values {
                // 元素出现在任意一个参数数组中，则跳过该元素
                if value.contains(element) {
                    continue elements
                }
            }
            result.append(element)
        }
        return result
    }

    /// 并集：将当前数组与参数数组合并并去重
    ///
    /// ```swift
    /// [1, 2, 3].hm_union([3, 4]) // [1, 2, 3, 4]
    /// ```
    ///
    /// - Parameter values: 需要合并的一个或多个数组
    /// - Returns: 并集数组，保持原有顺序
    func hm_union(_ values: [Element]...) -> Array {
        var result = self
        for array in values {
            for value in array {
                if !result.contains(value) {
                    result.append(value)
                }
            }
        }
        return result
    }

    /// 去重，返回唯一元素组成的数组（保持原有顺序）
    ///
    /// ```swift
    /// [1, 2, 2, 3, 3].hm_unique() // [1, 2, 3]
    /// ```
    ///
    /// - Note: 逐元素 `contains` 判重，复杂度 O(n²)；元素遵循 `Hashable` 时优先使用下方的 Set 特化版本
    func hm_unique() -> Array {
        // 原实现 reduce + $0 + [$1] 每次都会复制整个结果数组，改为原地 append
        var result = [Element]()
        for element in self where !result.contains(element) {
            result.append(element)
        }
        return result
    }
}

public extension Array where Element: Hashable {
    /// 去重（`Hashable` 特化版本，使用 Set 判重，复杂度 O(n)，保持原有顺序）
    func hm_unique() -> Array {
        var seen = Set<Element>()
        var result = [Element]()
        for element in self where seen.insert(element).inserted {
            result.append(element)
        }
        return result
    }
}

public extension Array where Element: Equatable {
    // MARK: - 相邻元素

    /// 获取指定元素的后一个元素
    ///
    /// - Parameter item: 指定元素（取第一个匹配项）
    /// - Returns: 后一个元素；元素不存在或已是最后一个时返回 `nil`
    func hm_after(item: Element) -> Element? {
        if let index = self.firstIndex(of: item), index + 1 < self.count { return self[index + 1] }
        return nil
    }
}
