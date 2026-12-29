//
//  Dictionary.swift
//  HMCoreKit
//
//  Dictionary 扩展：随机取值、合并、差集与过滤
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

public extension Dictionary {
    // MARK: - 随机取值

    /// 随机返回一个 value
    ///
    /// - Returns: 随机 value；空字典返回 `nil`
    func hm_random() -> Value? {
        return Array(values).hm_random()
    }

    // MARK: - 合并

    /// 合并多个字典，相同 key 时后面的值覆盖前面的值
    ///
    /// - Parameter dictionaries: 需要合并的一个或多个字典
    /// - Returns: 合并后的新字典
    func hm_union(_ dictionaries: Dictionary...) -> Dictionary {
        var result = self
        dictionaries.forEach { (dictionary) -> Void in
            dictionary.forEach { (key, value) -> Void in
                result[key] = value
            }
        }
        return result
    }

    // MARK: - 查询

    /// 是否包含指定的 key
    func hm_has(_ key: Key) -> Bool {
        return index(forKey: key) != nil
    }

    // MARK: - 转换与过滤

    /// 按键值对映射为数组
    ///
    /// - Parameter map: 映射闭包，入参为 `(key, value)`
    /// - Returns: 映射结果数组
    func hm_toArray<V>(_ map: (Key, Value) -> V) -> [V] {
        return self.map(map)
    }

    /// 按条件过滤字典
    ///
    /// - Parameter test: 过滤闭包，返回 `true` 保留该键值对
    /// - Returns: 过滤后的新字典
    func hm_filter(_ test: (Key, Value) -> Bool) -> Dictionary {
        var result = Dictionary()
        for (key, value) in self {
            if test(key, value) {
                result[key] = value
            }
        }
        return result
    }
}

public extension Dictionary where Value: Equatable {
    // MARK: - 差集

    /// 差集：移除与参数字典中 key 和 value 都相同的键值对
    ///
    /// - Note: 只有 key 相同而 value 不同的键值对会保留
    /// - Parameter dictionaries: 用于比较的一个或多个字典
    /// - Returns: 差集字典
    func hm_difference(_ dictionaries: [Key: Value]...) -> [Key: Value] {
        var result = self
        for dictionary in dictionaries {
            for (key, value) in dictionary {
                if result.hm_has(key) && result[key] == value {
                    result.removeValue(forKey: key)
                }
            }
        }
        return result
    }
}

public extension Dictionary where Key: Equatable {
    // MARK: - 拼接

    /// 拼接字典，相同 key 时参数字典的值覆盖当前值
    func hm_append(_ dict: [Key: Value]) -> [Key: Value] {
        var result = self
        for (k, v) in dict {
            result[k] = v
        }
        return result
    }
}
