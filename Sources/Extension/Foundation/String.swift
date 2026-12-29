//
//  Ex_String.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//
import CommonCrypto
import Foundation
import UIKit


// MARK: - 属性

public extension String {
    // MARK: - base64解密

    /// base64解密
    var hm_base64Decoded: String? {
        // https://github.com/Reza-Rg/Base64-Swift-Extension/blob/master/Base64.swift
        guard let decodedData = Data(base64Encoded: self) else { return nil }
        return String(data: decodedData, encoding: .utf8)
    }

    // MARK: - base64加密

    /// base64加密
    var hm_base64Encoded: String? {
        // https://github.com/Reza-Rg/Base64-Swift-Extension/blob/master/Base64.swift
        let plainData = self.data(using: .utf8)
        return plainData?.base64EncodedString()
    }

    // MARK: - 内容转换为驼峰

    /// 内容转换为驼峰
    var hm_camelCased: String {
        guard !self.isEmpty else { return self }
        let source = self.lowercased()
        let first = source[..<source.index(after: source.startIndex)]
        if source.contains(" ") {
            let connected = source.capitalized.replacingOccurrences(of: " ", with: "")
            let camel = connected.replacingOccurrences(of: "\n", with: "")
            let rest = String(camel.dropFirst())
            return first + rest
        }
        let rest = String(source.dropFirst())
        return first + rest
    }

    // MARK: - 是否有效的URL

    /// 是否有效的URL
    var hm_isValidUrl: Bool {
        return URL(string: self) != nil
    }

    // MARK: - 是否是有效的https

    /// 是否是有效的https
    var hm_isValidHttpsUrl: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme == "https"
    }

    // MARK: - 是否是有效的http

    /// 是否是有效的http
    var hm_isValidHttpUrl: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme == "http"
    }

    // MARK: - 是否是有效的文件路径

    /// 是否是有效的文件路径
    var hm_isValidFileUrl: Bool {
        return URL(string: self)?.isFileURL ?? false
    }

    // MARK: - 移除所有的空格和换行符

    /// 移除所有的空格和换行符
    var hm_withoutSpacesAndNewLines: String {
        return self.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "\n", with: "")
    }

    // MARK: - 字符串长度

    /// 字符串长度
    var hm_length: Int {
        let str = self as NSString
        return str.length
    }

    // MARK: - 转换为URL

    /// 转换为URL
    var hm_url: URL? {
        return URL(string: self)
    }

    // MARK: - 是否是数字

    /// 是否是数字
    var hm_isNumber: Bool {
        return NumberFormatter().number(from: self) != nil ? true : false
    }

    // MARK: - 转换为整型

    /// 转换为整型
    var hm_int: Int? {
        if let num = NumberFormatter().number(from: self) {
            return num.intValue
        } else {
            return nil
        }
    }

    /// 转换为整型, 默认为0
    var hm_intValue: Int {
        hm_int ?? 0
    }

    // MARK: - 转换为浮点数

    /// 转换为浮点数
    var hm_float: Float? {
        if let num = NumberFormatter().number(from: self) {
            return num.floatValue
        } else {
            return nil
        }
    }

    var hm_floatValue: Float {
        return hm_float ?? 0
    }

    // MARK: - 转换为双精度浮点数

    /// 转换为双精度浮点数
    var hm_double: Double? {
        if let num = NumberFormatter().number(from: self) {
            return num.doubleValue
        } else {
            return nil
        }
    }

    var hm_doubleValue: Double {
        return hm_double ?? 0
    }

    // MARK: - 转换为无符号64位整数

    /// 转换为无符号64位整数
    var hm_uInt64: UInt64? {
        if let num = NumberFormatter().number(from: self) {
            return num.uint64Value
        } else {
            return nil
        }
    }

    var hm_uInt64Value: UInt64 {
        return hm_uInt64 ?? 0
    }

    // MARK: - 转为Bool

    /// 转为Bool
    var hm_bool: Bool? {
        let trimmedString = self.lowercased()
        if trimmedString == "true" || trimmedString == "false" {
            return (trimmedString as NSString).boolValue
        }
        return nil
    }

    var hm_boolValue: Bool {
        return hm_bool ?? false
    }

    // MARK: - 16进制转10进制

    /// 16进制转10进制
    var hm_hexToInt: Int {
        let str = self.uppercased()
        var sum = 0
        for i in str.utf8 {
            sum = sum * 16 + Int(i) - 48 // 0-9从48开始
            if i >= 65 {
                sum -= 7 // A-Z 从65开始
            }
        }
        return sum
    }

    // MARK: - 汉字转拼音

    /// 汉字转拼音
    var hm_toPinYin: String {
        let mStr = NSMutableString(string: self)
        CFStringTransform(mStr, nil, kCFStringTransformToLatin, false)
        CFStringTransform(mStr, nil, kCFStringTransformStripDiacritics, false)
        let str = String(mStr).replacingOccurrences(of: " ", with: "")
        return str
    }

    // MARK: - 转换为NSString

    /// 转换为NSString
    var hm_nsString: NSString { return self as NSString }

    // MARK: - URL解码

    /// URL解码
    var hm_urlDecoded: String {
        return self.removingPercentEncoding ?? self
    }

    // MARK: - URL编码

    /// URL编码（适用于 query 参数值：& = + ? 等保留字符也会被编码；编码失败时返回原字符串）
    var hm_urlEncoded: String {
        // .urlHostAllowed 不会编码 &、=、+，直接用于 query 值会破坏参数结构
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&=+?")
        return self.addingPercentEncoding(withAllowedCharacters: allowed) ?? self
    }

    // MARK: - 转换为NSAttributedString

    /// 转换为NSAttributedString
    var hm_attributedString: NSAttributedString {
        return NSAttributedString(string: self)
    }

    /// 是否是手机号码
    var hm_isMobilePhone: Bool {
        let pattern = "^1[3456789]\\d{9}$"
        return hm_regex(pattern: pattern)
    }

    /// 是否是邮箱号码
    var hm_isEmail: Bool {
        let pattern = "^[a-zA-Z0-9_-]+@[a-zA-Z0-9_-]+(\\.[a-zA-Z0-9_-]+)+$"
        return hm_regex(pattern: pattern)
    }

    /// 是否是链接
    var hm_isLink: Bool {
        let pattern = "^((http[s]{0,1}|ftp)://[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)|(www.[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)"
        return hm_regex(pattern: pattern)
    }
    
    /// URL参数转化成字典（如 "a=1&b=%E4%B8%AD"，自动百分号解码）
    var hm_queryParameters: [String: String]? {
        var components = URLComponents()
        // 按百分号编码的query解析，由queryItems负责解码；
        // 不能先整体解码再拼URL，否则中文/空格会导致URL构造失败，值中编码的&、=也会被破坏
        components.percentEncodedQuery = self
        guard let queryItems = components.queryItems else {
            return nil
        }

        var parameters = [String: String]()
        for item in queryItems {
            parameters[item.name] = item.value
        }

        return parameters
    }
    
}

// MARK: - 方法

public extension String {
    // MARK: - 根据开始位置和长度截取字符串

    /// 根据开始位置和长度截取字符串
    /// - Parameters:
    ///   - start: 开始位置
    ///   - length: 长度
    /// - Returns: 截取的字符串
    func hm_subString(start: Int, length: Int = -1) -> String {
        let len = length
        var range: Range<String.Index> = self.startIndex ..< self.endIndex
        // 起始位置小于0；不处理
        if start < 0 {
            return String(self[range])
        }
        guard let startIdx = self.index(self.startIndex, offsetBy: start, limitedBy: self.endIndex) else {
            return String(self[range])
        }
        if len < 0 {
            range = startIdx ..< self.endIndex
            return String(self[range])
        }
        guard let endIdx = self.index(startIdx, offsetBy: len, limitedBy: self.endIndex) else {
            range = startIdx ..< self.endIndex
            return String(self[range])
        }
        range = startIdx ..< endIdx
        return String(self[range])
    }

    // MARK: - 字符串时间转换成Date 默认yyyy-MM-dd HH:mm:ss

    /// 字符串时间转换成Date 默认yyyy-MM-dd HH:mm:ss
    /// - Parameter format: 格式化样式  默认yyyy-MM-dd HH:mm:ss
    /// - Returns: Date
    func hm_toDate(format: String = "yyyy-MM-dd HH:mm:ss") -> Date? {
        return HMDateFormatterPool.formatter(format: format).date(from: self)
    }

    // MARK: - md5加密

    /// md5加密
    /// - Parameter digit: 字符位数；32为完整MD5（默认），16取32位结果的中间16位（第8~24位）
    func hm_md5(digit: Int = 32) -> String {
        let data = Data(self.utf8)
        var digest = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
        data.withUnsafeBytes { bytes in
            _ = CC_MD5(bytes.baseAddress, CC_LONG(data.count), &digest)
        }
        let full = digest.map { String(format: "%02x", $0) }.joined()
        if digit == 16 {
            return String(full.dropFirst(8).prefix(16))
        }
        return full
    }

    // MARK: - 正则查找符合的子串，并返回所有符合的子串数组

    /// 正则查找符合的子串，并返回所有符合的子串数组
    /// - Parameter regex: 正则表达式
    func hm_findForRegexInText(_ regex: String) -> [String] {
        let regular = try? NSRegularExpression(pattern: regex, options: [])
        let results = regular?.matches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count)) ?? []
        // NSRange是UTF-16偏移，必须转成String.Index再截取，否则emoji等多UTF-16单元字符会截乱
        return results.compactMap { result in
            guard let range = Range(result.range, in: self) else { return nil }
            return String(self[range])
        }
    }

    // MARK: - 正则查找符合的子串，并返回所有符合的子串位置

    /// 正则查找符合的子串，并返回所有符合的子串位置
    /// - Parameter regex: 正则表达式
    func hm_findForRegexInRange(_ regex: String) -> [NSRange] {
        let regular = try? NSRegularExpression(pattern: regex, options: [])
        let results = regular?.matches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count)) ?? []
        return results.map { $0.range }
    }

    // MARK: - 正则是否匹配

    /// 正则是否匹配
    /// - Parameters:
    ///   - pattern: 正则表达式
    ///   - options: 匹配选项；默认忽略大小写（保持旧行为），需要大小写敏感时传[]
    func hm_regex(pattern: String, options: NSRegularExpression.Options = .caseInsensitive) -> Bool {
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: options)
            let matches = regex.matches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count))
            return matches.count > 0
        } catch {
            return false
        }
    }

    // MARK: - 正则替换

    func hm_findForRegexAndReplace(pattern: String, with: String, options: NSRegularExpression.Options = []) -> String {
        do {
            let regular = try NSRegularExpression(pattern: pattern, options: options)
            return regular.stringByReplacingMatches(in: self, options: [], range: NSRange(location: 0, length: hm_length), withTemplate: with)
        } catch {
            // 正则表达式非法时保持原字符串不变
            return self
        }
    }

    // MARK: - 从bundle中获取图片;默认nil,从主工程中获取

    /// 从bundle中获取图片
    func hm_toImageFromBundle(aclass: AnyClass.Type? = nil) -> UIImage? {
        var bundle = Bundle.main
        if let cla = aclass {
            bundle = Bundle(for: cla)
        }
        return UIImage(named: self, in: bundle, compatibleWith: nil)
    }

    // MARK: - 指定宽度,获取高度

    /// 指定宽度,获取高度
    func hm_height(maxWidth: CGFloat, attributes: [NSAttributedString.Key: Any]) -> CGFloat {
        let str = self as NSString
        let size = str.boundingRect(with: .init(width: maxWidth, height: .greatestFiniteMagnitude), options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
        return size.height
    }

    /// 获取字符串所在的高度
    /// - Parameters:
    ///   - maxWidth: 限定的宽度
    ///   - font: 字体
    func hm_height(maxWidth: CGFloat, font: UIFont) -> CGFloat {
        return hm_height(maxWidth: maxWidth, attributes: [NSAttributedString.Key.font: font])
    }

    // MARK: - 指定高度,获取宽度

    /// 指定宽度,获取高度
    func hm_width(maxHeight: CGFloat, attributes: [NSAttributedString.Key: Any]) -> CGFloat {
        let str = self as NSString
        let size = str.boundingRect(with: .init(width: .greatestFiniteMagnitude, height: maxHeight), options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
        return size.width
    }

    /// 获取字符串所在的宽度
    /// - Parameters:
    ///   - maxHeight: 限定的高度
    ///   - font: 字体
    func hm_width(maxHeight: CGFloat, font: UIFont) -> CGFloat {
        return hm_width(maxHeight: maxHeight, attributes: [NSAttributedString.Key.font: font])
    }
}
