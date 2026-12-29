//
//  Data.swift
//  HMCoreKit
//
//  Data 扩展：安全截取、字符串与 JSON 转换
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

public extension Data {
    // MARK: - 截取

    /// 按起始位置和长度截取数据
    ///
    /// - Parameters:
    ///   - start: 起始位置（字节偏移）
    ///   - length: 截取长度
    /// - Returns: 截取的数据；`start` 越界或为负、`length <= 0` 时返回空 `Data`，超出末尾时截到末尾
    func hm_subData(start: Int, length: Int) -> Data {
        guard start >= 0, length > 0, start < self.count else { return Data() }
        let end = Swift.min(start + length, self.count)
        let startIndex = self.startIndex.advanced(by: start)
        let endIndex = self.startIndex.advanced(by: end)
        return self.subdata(in: startIndex ..< endIndex)
    }

    // MARK: - 转换

    /// 按指定编码转换为字符串
    ///
    /// - Parameter encoding: 字符编码，默认 UTF-8
    /// - Returns: 解码后的字符串；数据不符合编码时返回 `nil`
    func hm_toString(encoding: String.Encoding = .utf8) -> String? {
        return String(data: self, encoding: encoding)
    }

    /// 解析为 JSON 对象
    ///
    /// - Parameter options: 解析选项，默认无
    /// - Returns: 解析结果（`Dictionary`、`Array` 等）
    /// - Throws: 数据不是合法 JSON 时抛出 `JSONSerialization` 错误
    func hm_jsonObject(options: JSONSerialization.ReadingOptions = []) throws -> Any {
        return try JSONSerialization.jsonObject(with: self, options: options)
    }
}
