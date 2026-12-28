
//
//  Ex_Data.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation

// MARK: - 方法

public extension Data {
    // MARK: - 根据开始位置和长度截取数据

    /// 根据开始位置和长度截取数据（越界安全：start非法或length<=0返回空Data，超出末尾截到末尾）
    /// - Parameter start: 开始位置
    /// - Parameter length: 长度
    func hm_subData(start: Int, length: Int) -> Data {
        guard start >= 0, length > 0, start < self.count else { return Data() }
        let end = Swift.min(start + length, self.count)
        let startIndex = self.startIndex.advanced(by: start)
        let endIndex = self.startIndex.advanced(by: end)
        return self.subdata(in: startIndex ..< endIndex)
    }

    // MARK: - 转换成字符串

    /// 转换成字符串
    /// - Parameter encoding: 编码方式
    func hm_toString(encoding: String.Encoding = .utf8) -> String? {
        return String(data: self, encoding: encoding)
    }

    // MARK: - 转换成json

    /// 转换成json
    /// - Parameter options: 解析类型
    func hm_jsonObject(options: JSONSerialization.ReadingOptions = []) throws -> Any {
        return try JSONSerialization.jsonObject(with: self, options: options)
    }
}
