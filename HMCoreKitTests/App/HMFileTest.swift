//
//  HMFileTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
@testable import HMCoreKit

final class HMFileTest: XCTestCase {

    private let fileManager = FileManager.default
    private var workDirectory: URL!

    private var file: HMFile { HMFile.shared }

    override func setUpWithError() throws {
        try super.setUpWithError()
        workDirectory = fileManager.temporaryDirectory
            .appendingPathComponent("HMCoreKitTests-\(UUID().uuidString)", isDirectory: true)
        try fileManager.createDirectory(at: workDirectory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let workDirectory = workDirectory {
            try? fileManager.removeItem(at: workDirectory)
        }
        workDirectory = nil
        try super.tearDownWithError()
    }

    private func writeFile(name: String, bytes: Int) throws -> String {
        let path = workDirectory.appendingPathComponent(name).path
        try Data(repeating: 0, count: bytes).write(to: URL(fileURLWithPath: path))
        return path
    }

    // MARK: - 沙盒路径属性

    func testRootPath_isNotEmptyAndExists() {
        XCTAssertFalse(file.rootPath.isEmpty)
        XCTAssertTrue(fileManager.fileExists(atPath: file.rootPath))
    }

    func testDocumentPathAndUrl_pointToExistingDirectory() {
        let url = file.documentUrl
        XCTAssertNotNil(url)
        XCTAssertEqual(file.documentPath, url?.path)
        XCTAssertTrue(fileManager.fileExists(atPath: file.documentPath ?? ""))
    }

    func testLibraryPathAndUrl_pointToExistingDirectory() {
        let url = file.libraryUrl
        XCTAssertNotNil(url)
        XCTAssertEqual(file.libraryPath, url?.path)
        XCTAssertTrue(fileManager.fileExists(atPath: file.libraryPath ?? ""))
    }

    func testCachesPathAndUrl_pointToExistingDirectory() {
        let url = file.cachesUrl
        XCTAssertNotNil(url)
        XCTAssertEqual(file.cachesPath, url?.path)
        XCTAssertTrue(fileManager.fileExists(atPath: file.cachesPath ?? ""))
    }

    func testTempPath_isNotEmpty() {
        XCTAssertFalse(file.tempPath.isEmpty)
        XCTAssertTrue(fileManager.fileExists(atPath: file.tempPath))
    }

    // MARK: - createFolder(path:)

    func testCreateFolder_nilPath_returnsFalse() {
        XCTAssertFalse(file.createFolder(path: nil))
    }

    func testCreateFolder_newFolder_createsDirectory() {
        let path = workDirectory.appendingPathComponent("new/folder").path

        XCTAssertTrue(file.createFolder(path: path))
        XCTAssertTrue(fileManager.fileExists(atPath: path))
    }

    func testCreateFolder_existingFolder_returnsTrue() {
        let path = workDirectory.path
        XCTAssertTrue(file.createFolder(path: path))
    }

    // MARK: - getSizeFolder(path:)

    func testGetSizeFolder_nilPath_returnsZero() {
        XCTAssertEqual(file.getSizeFolder(path: nil), 0)
    }

    func testGetSizeFolder_notExistingPath_returnsZero() {
        let path = workDirectory.appendingPathComponent("not-exist").path
        XCTAssertEqual(file.getSizeFolder(path: path), 0)
    }

    func testGetSizeFolder_sumsNestedFiles() throws {
        _ = try writeFile(name: "a.txt", bytes: 100)
        let subFolder = workDirectory.appendingPathComponent("sub", isDirectory: true)
        try fileManager.createDirectory(at: subFolder, withIntermediateDirectories: true)
        try Data(repeating: 0, count: 200).write(to: subFolder.appendingPathComponent("b.txt"))

        XCTAssertEqual(file.getSizeFolder(path: workDirectory.path), 300)
    }

    // MARK: - deleteItem(url:completion:) / deleteItem(path:completion:)

    func testDeleteItemUrl_existingFile_completesWithoutError() throws {
        let path = try writeFile(name: "url.txt", bytes: 1)
        let exp = expectation(description: "删除完成")

        file.deleteItem(url: URL(fileURLWithPath: path)) { error in
            XCTAssertNil(error)
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3)
        XCTAssertFalse(fileManager.fileExists(atPath: path))
    }

    func testDeleteItemUrl_missingFile_completesWithError() {
        let url = workDirectory.appendingPathComponent("missing.txt")
        let exp = expectation(description: "删除完成")

        file.deleteItem(url: url) { error in
            XCTAssertNotNil(error)
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3)
    }

    func testDeleteItemPath_existingFile_completesWithoutError() throws {
        let path = try writeFile(name: "path.txt", bytes: 1)
        let exp = expectation(description: "删除完成")

        file.deleteItem(path: path) { error in
            XCTAssertNil(error)
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3)
        XCTAssertFalse(fileManager.fileExists(atPath: path))
    }

    func testDeleteItemPath_missingFile_completesWithError() {
        let exp = expectation(description: "删除完成")

        file.deleteItem(path: workDirectory.appendingPathComponent("missing.txt").path) { error in
            XCTAssertNotNil(error)
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3)
    }

    // MARK: - fileExist(filePath:)

    func testFileExist_existingAndMissing() throws {
        let path = try writeFile(name: "exist.txt", bytes: 1)
        XCTAssertTrue(file.fileExist(filePath: path))
        XCTAssertFalse(file.fileExist(filePath: workDirectory.appendingPathComponent("missing.txt").path))
    }

    // MARK: - removeAll(folder:)

    func testRemoveAll_existingFolder_emptiesButKeepsFolder() throws {
        _ = try writeFile(name: "a.txt", bytes: 1)
        _ = try writeFile(name: "b.txt", bytes: 1)

        XCTAssertTrue(file.removeAll(folder: workDirectory.path))
        XCTAssertTrue(fileManager.fileExists(atPath: workDirectory.path))
        XCTAssertEqual(try fileManager.contentsOfDirectory(atPath: workDirectory.path), [])
    }

    func testRemoveAll_missingFolder_createsIt() {
        let path = workDirectory.appendingPathComponent("created").path

        XCTAssertTrue(file.removeAll(folder: path))
        XCTAssertTrue(fileManager.fileExists(atPath: path))
    }

    // MARK: - fileCreateDate(path:)

    func testFileCreateDate_existingFile() throws {
        let path = try writeFile(name: "date.txt", bytes: 1)
        XCTAssertNotNil(file.fileCreateDate(path: path))
    }

    func testFileCreateDate_missingFile_returnsNil() {
        XCTAssertNil(file.fileCreateDate(path: workDirectory.appendingPathComponent("missing.txt").path))
    }

    // MARK: - getFileSize(path:)

    func testGetFileSize_existingFile() throws {
        let path = try writeFile(name: "size.txt", bytes: 321)
        XCTAssertEqual(file.getFileSize(path: path), 321)
    }

    func testGetFileSize_missingFile_returnsZero() {
        XCTAssertEqual(file.getFileSize(path: workDirectory.appendingPathComponent("missing.txt").path), 0)
    }

    // MARK: - renameFile(oldPath:newPath:)

    func testRenameFile_success() throws {
        let oldPath = try writeFile(name: "old.txt", bytes: 5)
        let newPath = workDirectory.appendingPathComponent("new.txt").path

        XCTAssertTrue(file.renameFile(oldPath: oldPath, newPath: newPath))
        XCTAssertFalse(fileManager.fileExists(atPath: oldPath))
        XCTAssertTrue(fileManager.fileExists(atPath: newPath))
    }

    func testRenameFile_samePath_returnsFalse() {
        XCTAssertFalse(file.renameFile(oldPath: "/tmp/a", newPath: "/tmp/a"))
    }

    func testRenameFile_missingSource_returnsFalse() {
        XCTAssertFalse(file.renameFile(oldPath: workDirectory.appendingPathComponent("missing.txt").path,
                                       newPath: workDirectory.appendingPathComponent("new.txt").path))
    }

    // MARK: - copyFile(oldPath:newPath:completionHandler:)

    func testCopyFile_success() throws {
        let oldPath = try writeFile(name: "source.txt", bytes: 8)
        let newPath = workDirectory.appendingPathComponent("copy.txt").path
        let exp = expectation(description: "复制完成")

        file.copyFile(oldPath: oldPath, newPath: newPath) { success, error in
            XCTAssertTrue(success)
            XCTAssertNil(error)
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3)
        XCTAssertTrue(fileManager.fileExists(atPath: oldPath))
        XCTAssertTrue(fileManager.fileExists(atPath: newPath))
    }

    func testCopyFile_missingSource_reportsFailure() {
        let exp = expectation(description: "复制失败")

        file.copyFile(oldPath: workDirectory.appendingPathComponent("missing.txt").path,
                      newPath: workDirectory.appendingPathComponent("copy.txt").path) { success, error in
            XCTAssertFalse(success)
            XCTAssertNotNil(error)
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3)
    }

    // MARK: - moveFile(oldPath:newPath:)

    func testMoveFile_success() throws {
        let oldPath = try writeFile(name: "move.txt", bytes: 3)
        let newPath = workDirectory.appendingPathComponent("moved.txt").path

        XCTAssertTrue(file.moveFile(oldPath: oldPath, newPath: newPath))
        XCTAssertFalse(fileManager.fileExists(atPath: oldPath))
        XCTAssertTrue(fileManager.fileExists(atPath: newPath))
    }

    func testMoveFile_missingSource_returnsFalse() {
        XCTAssertFalse(file.moveFile(oldPath: workDirectory.appendingPathComponent("missing.txt").path,
                                     newPath: workDirectory.appendingPathComponent("target.txt").path))
    }

    // MARK: - String 沙盒路径扩展

    func testInDocumentPathAndUrl() {
        let name = "hm_test_document.txt"
        let path = name.hm_inDocumentPath
        XCTAssertNotNil(path)
        XCTAssertTrue(path?.hasSuffix(name) ?? false)
        XCTAssertEqual(name.hm_inDocumentUrl?.lastPathComponent, name)
    }

    func testInCachesPathAndUrl() {
        let name = "hm_test_caches.txt"
        let path = name.hm_inCachesPath
        XCTAssertNotNil(path)
        XCTAssertTrue(path?.hasSuffix(name) ?? false)
        XCTAssertEqual(name.hm_inCachesUrl?.lastPathComponent, name)
    }

    func testInRootPath() {
        let path = "hm_test_root.txt".hm_inRootPath
        XCTAssertTrue(path.hasSuffix("hm_test_root.txt"))
        XCTAssertEqual(path, (file.rootPath as NSString).appendingPathComponent("hm_test_root.txt"))
    }

    func testInTempPath_hasNoDoubleSlash() {
        let path = "hm_test_temp.txt".hm_inTempPath
        XCTAssertTrue(path.hasSuffix("hm_test_temp.txt"))
        XCTAssertFalse(path.contains("//"))
    }
}
