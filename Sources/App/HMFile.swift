//
//  HMFile.swift
//  HMCoreKit
//
//  沙盒文件管理：目录路径、增删改查与大小统计
//  Created by huimin on 2020/3/23.
//  Copyright © 2020 huimin. All rights reserved.
//

import Foundation

/// 沙盒文件管理器（单例）
public final class HMFile {
    /// 单例对象
    public static let shared = HMFile()

    /// 文件管理对象
    private let fileManager = FileManager.default

    private init() {}

    // MARK: - 沙盒目录

    /// 沙盒根目录
    public var rootPath: String {
        return NSHomeDirectory()
    }

    /// Documents 目录路径
    ///
    /// 保存应用的重要数据文件和用户数据文件（如从网上下载的图片或音乐）；
    /// 应用更新时保留，并会被 iTunes/iCloud 备份
    public var documentPath: String? {
        return documentUrl?.path
    }

    /// Documents 目录 URL
    public var documentUrl: URL? {
        return fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
    }

    /// Library 目录路径
    public var libraryPath: String? {
        return libraryUrl?.path
    }

    /// Library 目录 URL
    public var libraryUrl: URL? {
        return fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first
    }

    /// Library/Caches 目录路径
    ///
    /// 保存应用运行时生成的缓存数据（如图片、视频、网络响应）；
    /// 系统可能在磁盘空间不足时清理该目录，应用需能重新生成其中内容，不会被 iTunes/iCloud 备份
    public var cachesPath: String? {
        return cachesUrl?.path
    }

    /// Library/Caches 目录 URL
    public var cachesUrl: URL? {
        return fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
    }

    /// 临时文件目录（`NSTemporaryDirectory`），系统会不定期清理
    public var tempPath: String {
        return NSTemporaryDirectory()
    }

    // MARK: - 创建文件夹

    /// 创建文件夹（自动创建中间目录，已存在时不报错）
    ///
    /// - Parameter path: 文件夹全路径；传 `nil` 返回 `false`
    /// - Returns: 是否创建成功（已存在视为成功）
    @discardableResult
    public func createFolder(path: String?) -> Bool {
        guard let path = path else {
            return false
        }

        do {
            try fileManager.createDirectory(atPath: path, withIntermediateDirectories: true, attributes: nil)
            return true
        } catch {
            HM.logger(content: "文件夹创建失败: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - 大小统计

    /// 递归统计文件夹内普通文件的总大小（字节）
    ///
    /// - Note: 只累加普通文件，跳过符号链接避免重复统计；使用 URL 枚举器批量预取属性，性能优于逐个 `attributesOfItem`
    /// - Parameter path: 文件夹全路径；传 `nil` 或目录不存在时返回 0
    /// - Returns: 总大小（字节）
    public func getSizeFolder(path: String?) -> Int64 {
        guard let path = path else {
            return 0
        }

        let keys: [URLResourceKey] = [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey]
        guard let enumerator = fileManager.enumerator(
            at: URL(fileURLWithPath: path),
            includingPropertiesForKeys: keys,
            options: [],
            errorHandler: nil
        ) else {
            return 0
        }
        var folderSize: Int64 = 0
        for case let fileUrl as URL in enumerator {
            guard let values = try? fileUrl.resourceValues(forKeys: Set(keys)),
                  values.isSymbolicLink != true,
                  values.isRegularFile == true else {
                continue
            }
            folderSize += Int64(values.fileSize ?? 0)
        }
        return folderSize
    }

    /// 获取单个文件的大小（字节），失败返回 0
    public func getFileSize(path: String) -> UInt64 {
        do {
            let attrs = try fileManager.attributesOfItem(atPath: path)
            return attrs[.size] as? UInt64 ?? 0
        } catch {
            HM.logger(content: "获取文件大小失败: \(error.localizedDescription)")
            return 0
        }
    }

    // MARK: - 删除

    /// 删除 URL 指定的文件或目录
    ///
    /// - Parameters:
    ///   - url: 目标 URL
    ///   - completion: 结果回调，成功时 error 为 `nil`
    public func deleteItem(url: URL, completion: ((Error?) -> Void)? = nil) {
        do {
            try fileManager.removeItem(at: url)
            completion?(nil)

        } catch {
            HM.logger(content: "item删除失败: \(error.localizedDescription)")
            completion?(error)
        }
    }

    /// 删除路径指定的文件或目录
    ///
    /// - Parameters:
    ///   - path: 目标全路径
    ///   - completion: 结果回调，成功时 error 为 `nil`
    public func deleteItem(path: String, completion: ((Error?) -> Void)? = nil) {
        do {
            try fileManager.removeItem(atPath: path)
            completion?(nil)
        } catch {
            HM.logger(content: "item删除失败: \(error.localizedDescription)")
            completion?(error)
        }
    }

    /// 删除文件夹中的所有内容（保留文件夹本身；文件夹不存在时自动创建）
    ///
    /// - Note: 逐个删除子项而不是"删掉整个文件夹再重建"，避免重建失败导致文件夹丢失，外部持有的目录路径/句柄始终有效
    /// - Parameter folder: 文件夹全路径
    /// - Returns: 是否全部清理成功
    @discardableResult
    public func removeAll(folder: String) -> Bool {
        guard fileManager.fileExists(atPath: folder) else {
            return createFolder(path: folder)
        }
        do {
            let contents = try fileManager.contentsOfDirectory(atPath: folder)
            for item in contents {
                try fileManager.removeItem(atPath: (folder as NSString).appendingPathComponent(item))
            }
            return true
        } catch {
            HM.logger(content: "删除文件夹所有内容失败: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - 属性查询

    /// 文件或目录是否存在
    public func fileExist(filePath: String) -> Bool {
        return fileManager.fileExists(atPath: filePath)
    }

    /// 获取文件创建时间，失败返回 `nil`
    public func fileCreateDate(path: String) -> Date? {
        do {
            let attrs = try fileManager.attributesOfItem(atPath: path)
            return attrs[.creationDate] as? Date
        } catch {
            HM.logger(content: "获取文件创建时间失败: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - 重命名 / 复制 / 移动

    /// 重命名（移动）文件
    ///
    /// - Parameters:
    ///   - oldPath: 原文件全路径
    ///   - newPath: 目标全路径；与原路径相同时不处理并返回 `false`
    /// - Returns: 是否成功
    @discardableResult
    public func renameFile(oldPath: String, newPath: String) -> Bool {
        // 名字一样不处理
        guard oldPath != newPath else { return false }
        do {
            try fileManager.moveItem(atPath: oldPath, toPath: newPath)
            return true
        } catch {
            HM.logger(content: "文件重命名失败: \(error.localizedDescription)")
            return false
        }
    }

    /// 复制文件
    ///
    /// - Parameters:
    ///   - oldPath: 原文件全路径
    ///   - newPath: 目标全路径（目标已存在时会失败）
    ///   - completionHandler: 结果回调，包含是否成功与错误信息
    public func copyFile(oldPath: String,
                         newPath: String,
                         completionHandler: ((_ success: Bool, _ error: Error?) -> Void)? = nil) {
        do {
            try fileManager.copyItem(atPath: oldPath, toPath: newPath)
            completionHandler?(true, nil)
        } catch {
            HM.logger(content: "复制文件失败: \(error.localizedDescription)")
            completionHandler?(false, error)
        }
    }

    /// 移动文件
    ///
    /// - Parameters:
    ///   - oldPath: 原文件全路径
    ///   - newPath: 目标全路径（目标已存在时会失败）
    /// - Returns: 是否成功
    @discardableResult
    public func moveFile(oldPath: String, newPath: String) -> Bool {
        do {
            try fileManager.moveItem(atPath: oldPath, toPath: newPath)
            return true
        } catch {
            HM.logger(content: "移动文件失败: \(error.localizedDescription)")
            return false
        }
    }
}

public extension String {
    // MARK: - 沙盒路径拼接

    /// 拼接为 Documents 目录下的路径（字符串本身作为相对路径/文件名）
    var hm_inDocumentPath: String? {
        guard let doc = HMFile.shared.documentPath else { return nil }
        return (doc as NSString).appendingPathComponent(self)
    }

    /// 拼接为 Documents 目录下的 URL
    var hm_inDocumentUrl: URL? {
        return HMFile.shared.documentUrl?.appendingPathComponent(self)
    }

    /// 拼接为 Library/Caches 目录下的路径
    var hm_inCachesPath: String? {
        guard let caches = HMFile.shared.cachesPath else { return nil }
        return (caches as NSString).appendingPathComponent(self)
    }

    /// 拼接为 Library/Caches 目录下的 URL
    var hm_inCachesUrl: URL? {
        return HMFile.shared.cachesUrl?.appendingPathComponent(self)
    }

    /// 拼接为沙盒根目录下的路径
    var hm_inRootPath: String {
        return (HMFile.shared.rootPath as NSString).appendingPathComponent(self)
    }

    /// 拼接为临时目录下的路径
    var hm_inTempPath: String {
        // NSTemporaryDirectory()自带末尾"/"，用appendingPathComponent避免出现双斜杠
        return (HMFile.shared.tempPath as NSString).appendingPathComponent(self)
    }
}
