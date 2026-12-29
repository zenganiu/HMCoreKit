//
//  UIImageViewExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

/// 拦截 URLSession 请求，返回本地构造的响应，避免单元测试访问真实网络
private final class MockURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    override func startLoading() {
        guard let handler = MockURLProtocol.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

final class UIImageViewExtensionTest: XCTestCase {

    private var mockSession: URLSession!

    override func setUp() {
        super.setUp()
        MockURLProtocol.handler = nil
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        mockSession = URLSession(configuration: configuration)
    }

    override func tearDown() {
        mockSession.invalidateAndCancel()
        mockSession = nil
        MockURLProtocol.handler = nil
        super.tearDown()
    }

    /// 配置模拟响应：根据路径返回指定图片，状态码与 Content-Type 可指定
    private func stubImage(_ images: [String: (UIImage, Int, String)]) {
        MockURLProtocol.handler = { request in
            guard
                let url = request.url,
                let entry = images[url.path],
                let response = HTTPURLResponse(url: url,
                                               statusCode: entry.1,
                                               httpVersion: "HTTP/1.1",
                                               headerFields: ["Content-Type": entry.2])
            else {
                throw URLError(.badURL)
            }
            guard let data = entry.0.pngData() else {
                throw URLError(.cannotDecodeContentData)
            }
            return (response, data)
        }
    }

    // MARK: - 便利初始化

    func testInitWithImage_setsImageAndContentMode() {
        let source = UIImage(color: .red, size: CGSize(width: 4, height: 4))

        let imageView = UIImageView(aImage: source, mode: .scaleToFill)

        XCTAssertNotNil(imageView.image)
        XCTAssertEqual(imageView.contentMode, .scaleToFill)
    }

    // MARK: - hm_download

    func testDownload_setsPlaceholderAndContentModeSynchronously() {
        let imageView = UIImageView()
        let placeholder = UIImage(color: .green, size: CGSize(width: 2, height: 2))
        stubImage(["/image.png": (UIImage(color: .red, size: CGSize(width: 10, height: 10)), 200, "image/png")])

        imageView.hm_download(from: URL(string: "https://example.com/image.png")!,
                              contentMode: .center,
                              placeholder: placeholder,
                              session: mockSession)

        XCTAssertEqual(imageView.contentMode, .center)
        XCTAssertEqual(imageView.image?.size, placeholder.size)
    }

    func testDownload_successLoadsImageOnMainThread() {
        let imageView = UIImageView()
        stubImage(["/image.png": (UIImage(color: .red, size: CGSize(width: 12, height: 12)), 200, "image/png")])
        let exp = expectation(description: "下载完成")
        var callbackImage: UIImage?
        var callbackOnMainThread = false

        imageView.hm_download(from: URL(string: "https://example.com/image.png")!,
                              session: mockSession) { image in
            callbackImage = image
            callbackOnMainThread = Thread.isMainThread
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3.0)

        XCTAssertTrue(callbackOnMainThread)
        XCTAssertEqual(callbackImage?.size, CGSize(width: 12, height: 12))
        XCTAssertEqual(imageView.image?.size, CGSize(width: 12, height: 12))
    }

    func testDownload_httpError_callsCompletionWithNilOnMainThread() {
        let imageView = UIImageView()
        stubImage(["/error.png": (UIImage(color: .red, size: CGSize(width: 8, height: 8)), 404, "image/png")])
        let exp = expectation(description: "失败回调")
        var callbackImage: UIImage?
        var callbackOnMainThread = false

        imageView.hm_download(from: URL(string: "https://example.com/error.png")!,
                              session: mockSession) { image in
            callbackImage = image
            callbackOnMainThread = Thread.isMainThread
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3.0)

        XCTAssertTrue(callbackOnMainThread)
        XCTAssertNil(callbackImage)
    }

    func testDownload_invalidImageData_callsCompletionWithNil() {
        let imageView = UIImageView()
        MockURLProtocol.handler = { request in
            let url = request.url!
            let response = HTTPURLResponse(url: url,
                                           statusCode: 200,
                                           httpVersion: "HTTP/1.1",
                                           headerFields: ["Content-Type": "text/plain"])!
            return (response, Data("plain text".utf8))
        }
        let exp = expectation(description: "非法图片数据回调")
        var callbackImage: UIImage?

        imageView.hm_download(from: URL(string: "https://example.com/file")!,
                              session: mockSession) { image in
            callbackImage = image
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3.0)

        XCTAssertNil(callbackImage)
        XCTAssertNil(imageView.image)
    }

    func testDownload_networkError_callsCompletionWithNil() {
        let imageView = UIImageView()
        MockURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }
        let exp = expectation(description: "网络错误回调")
        var callbackImage: UIImage? = UIImage(color: .red, size: CGSize(width: 1, height: 1))

        imageView.hm_download(from: URL(string: "https://example.com/any.png")!,
                              session: mockSession) { image in
            callbackImage = image
            exp.fulfill()
        }

        wait(for: [exp], timeout: 3.0)

        XCTAssertNil(callbackImage)
    }

    func testDownload_secondCallDiscardsStaleResultFromFirstCall() {
        let imageView = UIImageView()
        stubImage([
            "/first.png": (UIImage(color: .red, size: CGSize(width: 10, height: 10)), 200, "image/png"),
            "/second.png": (UIImage(color: .blue, size: CGSize(width: 20, height: 20)), 200, "image/png"),
        ])

        var firstCallbackCount = 0
        let secondExp = expectation(description: "第二次下载完成")
        var secondImage: UIImage?

        // 连续发起两次请求，第二次应取消第一次，且第一次的结果不应覆盖第二次
        imageView.hm_download(from: URL(string: "https://example.com/first.png")!,
                              session: mockSession) { _ in
            firstCallbackCount += 1
        }
        imageView.hm_download(from: URL(string: "https://example.com/second.png")!,
                              session: mockSession) { image in
            secondImage = image
            secondExp.fulfill()
        }

        wait(for: [secondExp], timeout: 3.0)
        // 再给可能的旧回调一点主线程运行时间
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))

        XCTAssertEqual(firstCallbackCount, 0)
        XCTAssertEqual(secondImage?.size, CGSize(width: 20, height: 20))
        XCTAssertEqual(imageView.image?.size, CGSize(width: 20, height: 20))
    }

    // MARK: - hm_blur(withStyle:)

    func testBlur_addsVisualEffectViewAndClips() {
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        XCTAssertFalse(imageView.clipsToBounds)

        imageView.hm_blur(withStyle: .dark)

        XCTAssertTrue(imageView.clipsToBounds)
        XCTAssertEqual(imageView.subviews.count, 1)
        XCTAssertTrue(imageView.subviews.first is UIVisualEffectView)
        XCTAssertEqual(imageView.subviews.first?.frame, imageView.bounds)
    }

    func testBlur_defaultStyle_doesNotCrash() {
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        imageView.hm_blur()
        XCTAssertEqual(imageView.subviews.count, 1)
    }

    // MARK: - hm_blurred(withStyle:)

    func testBlurred_returnsSameInstanceWithBlurApplied() {
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))

        let result = imageView.hm_blurred(withStyle: .extraLight)

        XCTAssertTrue(result === imageView)
        XCTAssertEqual(imageView.subviews.count, 1)
        XCTAssertTrue(imageView.clipsToBounds)
    }
}
