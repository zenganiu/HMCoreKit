//
//  HMFile.swift
//  HMCoreKit
//
//  Created by huimin on 2020/3/23.
//  Copyright © 2020 huimin. All rights reserved.
//

import Foundation

/// 文件管理
public final class HMFile {
    /// 单例对象
    public static let shared = HMFile()

    /// 文件管理对象
    private let fileManager = FileManager.default

    private init() {}

    /// 沙盒根目录
    public var rootPath: String {
        return NSHomeDirectory()
    }

    /*
     保存应用程序的重要数据文件和用户数据文件等(例如从网上下载的图片或音乐文件);
     该文件夹在应用程序更新时会自动备份，在连接iTunes时也可以自动同步备份其中的数据
     */
    /// 沙盒document 路径
    public var documentPath: String? {
        return documentUrl?.path
    }

    /// 沙盒document URL
    public var documentUrl: URL? {
        return fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
    }

    /// 沙盒library 路径
    public var libraryPath: String? {
        return libraryUrl?.path
    }

    /// 沙盒library Url
    public var libraryUrl: URL? {
        return fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first
    }

    /*
     保存应用运行时生成的缓存数据(如图片、视频、网络响应等);
     系统可能在磁盘空间不足时清理该目录，应用需能重新生成其中内容，不会被iTunes/iCloud备份
     */
    /// 沙盒library/caches 路径
    public var cachesPath: String? {
        return cachesUrl?.path
    }

    /// 沙盒library/caches URL
    public var cachesUrl: URL? {
        return fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
    }

    /// 沙盒临时文件路径
    public var tempPath: String {
        return NSTemporaryDirectory()
    }

    // MARK: - 创建文件夹,已存在不会创建

    /// 创建文件夹，已存在不会创建
    /// - Parameter path: 文件夹路径(全路径)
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

    // MARK: - 获取文件夹大小(单位: 字节) 不存在将返回0

    /// 获取文件夹大小(单位: 字节) 不存在将返回0
    ///
    /// 递归遍历所有子目录，只累加普通文件的大小，跳过符号链接避免重复统计；
    /// 使用URL枚举器批量预取文件属性，比逐个attributesOfItem快得多
    /// - Parameter path: 文件夹路径(全路径)
    /// - Returns: 文件夹内普通文件总大小（字节）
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

    // MARK: - 删除文件: URL路径

    /// 删除文件: URL路径
    /// - Parameters:
    ///   - url: 文件路径
    ///   - completion: 操作结果回调
    public func deleteItem(url: URL, completion: ((Error?) -> Void)? = nil) {
        do {
            try fileManager.removeItem(at: url)
            completion?(nil)

        } catch {
            HM.logger(content: "item删除失败: \(error.localizedDescription)")
            completion?(error)
        }
    }

    // MARK: - 删除文件: String路径

    /// 删除文件: String路径
    /// - Parameters:
    ///   - path: 文件路径
    ///   - completion: 操作结果回调
    public func deleteItem(path: String, completion: ((Error?) -> Void)? = nil) {
        do {
            try fileManager.removeItem(atPath: path)
            completion?(nil)
        } catch {
            HM.logger(content: "item删除失败: \(error.localizedDescription)")
            completion?(error)
        }
    }

    // MARK: - 判断文件是否存在

    /// 判断文件是否存在
    /// - Parameter filePath: 文件路径
    /// - Returns: 文件是否存在bool
    public func fileExist(filePath: String) -> Bool {
        return fileManager.fileExists(atPath: filePath)
    }

    // MARK: - 删除文件夹所有内容

    /// 删除文件夹所有内容（保留文件夹本身；文件夹不存在时自动创建）
    ///
    /// 逐个删除子项而不是"删掉整个文件夹再重建"：
    /// 避免重建失败导致文件夹丢失，外部持有的目录路径/句柄也始终有效
    /// - Parameter folder: 文件夹路径(全路径)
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

    // MARK: - 获取文件创建时间

    /// 获取文件创建时间
    /// - Parameter path: 文件路径
    /// - Returns: 时间
    public func fileCreateDate(path: String) -> Date? {
        do {
            let attrs = try fileManager.attributesOfItem(atPath: path)
            return attrs[.creationDate] as? Date
        } catch {
            HM.logger(content: "获取文件创建时间失败: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - 获取文件大小

    /// 获取文件大小
    /// - Parameter path: 文件路径
    /// - Returns: 大小（byte）
    public func getFileSize(path: String) -> UInt64 {
        do {
            let attrs = try fileManager.attributesOfItem(atPath: path)
            return attrs[.size] as? UInt64 ?? 0
        } catch {
            HM.logger(content: "获取文件大小失败: \(error.localizedDescription)")
            return 0
        }
    }

    // MARK: - 重命名文件

    /// 重命名文件
    /// - Parameters:
    ///   - oldPath: 旧名称
    ///   - newPath: 新名称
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

    // MARK: - 复制文件

    /// 复制文件
    /// - Parameters:
    ///   - oldPath: 旧文件路径
    ///   - newPath: 新文件路径
    ///   - completionHandler: 操作结果回调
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

    // MARK: - 移动文件

    /// 移动文件
    /// - Parameters:
    ///   - oldPath: 旧文件路径
    ///   - newPath: 新文件路径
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
    /// 生成在沙盒Document文件夹中的路径
    var hm_inDocumentPath: String? {
        guard let doc = HMFile.shared.documentPath else { return nil }
        return (doc as NSString).appendingPathComponent(self)
    }

    /// 生成在沙盒Document文件夹中的URL
    var hm_inDocumentUrl: URL? {
        return HMFile.shared.documentUrl?.appendingPathComponent(self)
    }

    /// 生成在沙盒Library/Caches文件夹中的路径
    var hm_inCachesPath: String? {
        guard let caches = HMFile.shared.cachesPath else { return nil }
        return (caches as NSString).appendingPathComponent(self)
    }

    /// 生成在沙盒Library/Caches文件夹中的URL
    var hm_inCachesUrl: URL? {
        return HMFile.shared.cachesUrl?.appendingPathComponent(self)
    }

    /// 生成在沙盒根目录文件夹中的路径
    var hm_inRootPath: String {
        return (HMFile.shared.rootPath as NSString).appendingPathComponent(self)
    }

    /// 生成在沙盒临时文件夹中的路径
    var hm_inTempPath: String {
        // NSTemporaryDirectory()自带末尾"/"，用appendingPathComponent避免出现双斜杠
        return (HMFile.shared.tempPath as NSString).appendingPathComponent(self)
    }
}