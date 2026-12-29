//
//  String.swift
//  HMCoreKit
//
//  String 扩展：编解码、类型转换、正则、校验与尺寸计算
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//
import CommonCrypto
import Foundation
import UIKit

public extension String {
    // MARK: - Base64

    /// Base64 解码
    ///
    /// - Returns: 解码后的 UTF-8 字符串；不是合法 Base64 或内容不是 UTF-8 时返回 `nil`
    var hm_base64Decoded: String? {
        // https://github.com/Reza-Rg/Base64-Swift-Extension/blob/master/Base64.swift
        guard let decodedData = Data(base64Encoded: self) else { return nil }
        return String(data: decodedData, encoding: .utf8)
    }

    /// Base64 编码（按 UTF-8 字节编码）
    var hm_base64Encoded: String? {
        // https://github.com/Reza-Rg/Base64-Swift-Extension/blob/master/Base64.swift
        let plainData = self.data(using: .utf8)
        return plainData?.base64EncodedString()
    }

    // MARK: - 格式转换

    /// 转换为小驼峰格式（首字母小写，空格分词的后续单词首字母大写）
    ///
    /// ```swift
    /// "hello world".hm_camelCased // "helloWorld"
    /// ```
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

    /// 移除所有空格和换行符
    var hm_withoutSpacesAndNewLines: String {
        return self.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "\n", with: "")
    }

    /// 字符串长度（UTF-16 单元数，等价于 `NSString.length`；emoji 等多单元字符会按多个计数）
    var hm_length: Int {
        let str = self as NSString
        return str.length
    }

    /// 转换为 NSString
    var hm_nsString: NSString { return self as NSString }

    /// 转换为 NSAttributedString（无附加属性）
    var hm_attributedString: NSAttributedString {
        return NSAttributedString(string: self)
    }

    /// 汉字转拼音（无声调、无空格）
    var hm_toPinYin: String {
        let mStr = NSMutableString(string: self)
        CFStringTransform(mStr, nil, kCFStringTransformToLatin, false)
        CFStringTransform(mStr, nil, kCFStringTransformStripDiacritics, false)
        let str = String(mStr).replacingOccurrences(of: " ", with: "")
        return str
    }

    // MARK: - URL

    /// 是否能被 `URL(string:)` 解析
    ///
    /// - Note: 仅判断系统解析是否成功，不代表一定是合法的网络地址；不同系统版本的解析规则有差异
    var hm_isValidUrl: Bool {
        return URL(string: self) != nil
    }

    /// 是否是 https 链接（scheme 为 `https`）
    var hm_isValidHttpsUrl: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme == "https"
    }

    /// 是否是 http 链接（scheme 为 `http`）
    var hm_isValidHttpUrl: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme == "http"
    }

    /// 是否是文件路径 URL（`isFileURL`）
    var hm_isValidFileUrl: Bool {
        return URL(string: self)?.isFileURL ?? false
    }

    /// 转换为 URL，无法解析时返回 `nil`
    var hm_url: URL? {
        return URL(string: self)
    }

    /// URL 百分号解码，解码失败时返回原字符串
    var hm_urlDecoded: String {
        return self.removingPercentEncoding ?? self
    }

    /// URL 百分号编码，适用于 query 参数值
    ///
    /// - Note: `&`、`=`、`+`、`?` 等保留字符也会被编码，避免破坏 query 结构；编码失败时返回原字符串
    var hm_urlEncoded: String {
        // .urlHostAllowed 不会编码 &、=、+，直接用于 query 值会破坏参数结构
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&=+?")
        return self.addingPercentEncoding(withAllowedCharacters: allowed) ?? self
    }

    /// 将 URL query 字符串解析为字典（如 `"a=1&b=%E4%B8%AD"`，自动百分号解码）
    ///
    /// - Returns: 参数字典；解析失败时返回 `nil`，相同 key 后面的值覆盖前面的值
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

    // MARK: - 数值转换

    /// 是否能被 `NumberFormatter` 解析为数字
    var hm_isNumber: Bool {
        return NumberFormatter().number(from: self) != nil ? true : false
    }

    /// 转换为 Int，无法解析时返回 `nil`
    var hm_int: Int? {
        if let num = NumberFormatter().number(from: self) {
            return num.intValue
        } else {
            return nil
        }
    }

    /// 转换为 Int，无法解析时返回 0
    var hm_intValue: Int {
        hm_int ?? 0
    }

    /// 转换为 Float，无法解析时返回 `nil`
    var hm_float: Float? {
        if let num = NumberFormatter().number(from: self) {
            return num.floatValue
        } else {
            return nil
        }
    }

    /// 转换为 Float，无法解析时返回 0
    var hm_floatValue: Float {
        return hm_float ?? 0
    }

    /// 转换为 Double，无法解析时返回 `nil`
    var hm_double: Double? {
        if let num = NumberFormatter().number(from: self) {
            return num.doubleValue
        } else {
            return nil
        }
    }

    /// 转换为 Double，无法解析时返回 0
    var hm_doubleValue: Double {
        return hm_double ?? 0
    }

    /// 转换为 UInt64，无法解析时返回 `nil`
    var hm_uInt64: UInt64? {
        if let num = NumberFormatter().number(from: self) {
            return num.uint64Value
        } else {
            return nil
        }
    }

    /// 转换为 UInt64，无法解析时返回 0
    var hm_uInt64Value: UInt64 {
        return hm_uInt64 ?? 0
    }

    // MARK: - Bool 转换

    /// 转换为 Bool，仅识别 `"true"` / `"false"`（不区分大小写），其他内容返回 `nil`
    var hm_bool: Bool? {
        let trimmedString = self.lowercased()
        if trimmedString == "true" || trimmedString == "false" {
            return (trimmedString as NSString).boolValue
        }
        return nil
    }

    /// 转换为 Bool，无法识别时返回 `false`
    var hm_boolValue: Bool {
        return hm_bool ?? false
    }

    // MARK: - 进制转换

    /// 十六进制字符串转十进制整数
    ///
    /// - Important: 仅接受 `[0-9A-Fa-f]` 字符，包含其他字符时结果无意义，调用前请自行校验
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

    // MARK: - 格式校验

    /// 是否是中国大陆手机号（`1` 开头，第二位 3～9，共 11 位）
    var hm_isMobilePhone: Bool {
        let pattern = "^1[3456789]\\d{9}$"
        return hm_regex(pattern: pattern)
    }

    /// 是否是常见格式的邮箱地址
    var hm_isEmail: Bool {
        let pattern = "^[a-zA-Z0-9_-]+@[a-zA-Z0-9_-]+(\\.[a-zA-Z0-9_-]+)+$"
        return hm_regex(pattern: pattern)
    }

    /// 是否是常见格式的链接（http/https/ftp 或 www 开头）
    var hm_isLink: Bool {
        let pattern = "^((http[s]{0,1}|ftp)://[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)|(www.[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)"
        return hm_regex(pattern: pattern)
    }
}

public extension String {
    // MARK: - 截取

    /// 按起始位置和长度截取字符串（按 Character 计数，emoji 不会被截断）
    ///
    /// - Parameters:
    ///   - start: 起始位置；为负或超出末尾时返回原字符串
    ///   - length: 截取长度，默认 -1 表示截到末尾；超出末尾时截到末尾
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

    // MARK: - 日期与加密

    /// 按指定格式转换为 Date
    ///
    /// - Parameter format: 日期格式，默认 `"yyyy-MM-dd HH:mm:ss"`；日历年用 `yyyy` 而非 `YYYY`
    /// - Returns: 解析出的日期；格式不匹配时返回 `nil`
    func hm_toDate(format: String = "yyyy-MM-dd HH:mm:ss") -> Date? {
        return HMDateFormatterPool.formatter(format: format).date(from: self)
    }

    /// MD5 摘要（小写十六进制）
    ///
    /// - Parameter digit: 结果位数；32 为完整 MD5（默认），16 取 32 位结果的中间 16 位（第 8～24 位）
    /// - Returns: MD5 字符串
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

    // MARK: - 正则

    /// 正则查找所有匹配的子串
    ///
    /// - Parameter regex: 正则表达式；非法正则返回空数组
    /// - Returns: 匹配的子串数组（NSRange 已正确转换为 String.Index，emoji 不会截乱）
    func hm_findForRegexInText(_ regex: String) -> [String] {
        let regular = try? NSRegularExpression(pattern: regex, options: [])
        let results = regular?.matches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count)) ?? []
        // NSRange是UTF-16偏移，必须转成String.Index再截取，否则emoji等多UTF-16单元字符会截乱
        return results.compactMap { result in
            guard let range = Range(result.range, in: self) else { return nil }
            return String(self[range])
        }
    }

    /// 正则查找所有匹配的位置
    ///
    /// - Parameter regex: 正则表达式；非法正则返回空数组
    /// - Returns: 匹配位置的 NSRange 数组（UTF-16 偏移，可直接用于 NSAttributedString）
    func hm_findForRegexInRange(_ regex: String) -> [NSRange] {
        let regular = try? NSRegularExpression(pattern: regex, options: [])
        let results = regular?.matches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count)) ?? []
        return results.map { $0.range }
    }

    /// 是否存在正则匹配
    ///
    /// - Parameters:
    ///   - pattern: 正则表达式；非法正则返回 `false`
    ///   - options: 匹配选项，默认忽略大小写（保持旧行为），需要大小写敏感时传 `[]`
    /// - Returns: 是否有匹配
    func hm_regex(pattern: String, options: NSRegularExpression.Options = .caseInsensitive) -> Bool {
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: options)
            let matches = regex.matches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count))
            return matches.count > 0
        } catch {
            return false
        }
    }

    /// 正则替换所有匹配内容
    ///
    /// - Parameters:
    ///   - pattern: 正则表达式；非法正则返回原字符串
    ///   - with: 替换模板，支持 `$1` 等捕获组引用
    ///   - options: 匹配选项，默认无
    /// - Returns: 替换后的字符串
    func hm_findForRegexAndReplace(pattern: String, with: String, options: NSRegularExpression.Options = []) -> String {
        do {
            let regular = try NSRegularExpression(pattern: pattern, options: options)
            return regular.stringByReplacingMatches(in: self, options: [], range: NSRange(location: 0, length: hm_length), withTemplate: with)
        } catch {
            // 正则表达式非法时保持原字符串不变
            return self
        }
    }

    // MARK: - 图片

    /// 按字符串作为图片名，从 bundle 中加载图片
    ///
    /// - Parameter aclass: 用于定位 bundle 的类，默认 `nil` 表示主工程 bundle
    /// - Returns: 图片；不存在时返回 `nil`
    func hm_toImageFromBundle(aclass: AnyClass.Type? = nil) -> UIImage? {
        var bundle = Bundle.main
        if let cla = aclass {
            bundle = Bundle(for: cla)
        }
        return UIImage(named: self, in: bundle, compatibleWith: nil)
    }

    // MARK: - 尺寸计算

    /// 计算限制最大宽度时文本的高度
    ///
    /// - Parameters:
    ///   - maxWidth: 最大宽度
    ///   - attributes: 文本属性（字体等）
    /// - Returns: 文本高度（未取整）
    func hm_height(maxWidth: CGFloat, attributes: [NSAttributedString.Key: Any]) -> CGFloat {
        let str = self as NSString
        let size = str.boundingRect(with: .init(width: maxWidth, height: .greatestFiniteMagnitude), options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
        return size.height
    }

    /// 计算指定字体下、限制最大宽度时文本的高度
    ///
    /// - Parameters:
    ///   - maxWidth: 最大宽度
    ///   - font: 字体
    /// - Returns: 文本高度（未取整）
    func hm_height(maxWidth: CGFloat, font: UIFont) -> CGFloat {
        return hm_height(maxWidth: maxWidth, attributes: [NSAttributedString.Key.font: font])
    }

    /// 计算限制最大高度时文本的宽度
    ///
    /// - Parameters:
    ///   - maxHeight: 最大高度
    ///   - attributes: 文本属性（字体等）
    /// - Returns: 文本宽度（未取整）
    func hm_width(maxHeight: CGFloat, attributes: [NSAttributedString.Key: Any]) -> CGFloat {
        let str = self as NSString
        let size = str.boundingRect(with: .init(width: .greatestFiniteMagnitude, height: maxHeight), options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
        return size.width
    }

    /// 计算指定字体下、限制最大高度时文本的宽度
    ///
    /// - Parameters:
    ///   - maxHeight: 最大高度
    ///   - font: 字体
    /// - Returns: 文本宽度（未取整）
    func hm_width(maxHeight: CGFloat, font: UIFont) -> CGFloat {
        return hm_width(maxHeight: maxHeight, attributes: [NSAttributedString.Key.font: font])
    }
}
