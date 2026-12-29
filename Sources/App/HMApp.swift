//
//  HMApp.swift
//  HMCoreKit
//
//  App 全局信息：版本、运行环境、屏幕参数与系统能力封装
//  Created by huimin on 2019/9/25.
//  Copyright © 2019 huimin. All rights reserved.
//

import SystemConfiguration
import SystemConfiguration.CaptiveNetwork
import UIKit

/// App 全局信息入口
public enum HMApp { }

public extension HMApp {
    // MARK: - 应用信息

    /// 应用显示名称（优先 `CFBundleDisplayName`，其次 `CFBundleName`）
    static var appDisplayName: String? {
        if let bundleDisplayName = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String {
            return bundleDisplayName
        } else if let bundleName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String {
            return bundleName
        }
        return nil
    }

    /// 应用版本号（`CFBundleShortVersionString`，如 `"1.2.0"`）
    static var appVersion: String? {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }

    /// 应用构建版本号（`CFBundleVersion`，如 `"102"`）
    static var appBuild: String? {
        return Bundle.main.object(forInfoDictionaryKey: kCFBundleVersionKey as String) as? String
    }

    /// 应用 Bundle 标识符
    static var appBundleID: String? {
        return Bundle.main.bundleIdentifier
    }

    /// 版本号与构建号的组合字符串（如 `"v1.2.0(102)"`；两者相同时为 `"v1.2.0"`，缺失时返回 `nil`）
    static var appVersionAndBuild: String? {
        if appVersion != nil && appBuild != nil {
            if appVersion == appBuild {
                return "v\(appVersion!)"
            } else {
                return "v\(appVersion!)(\(appBuild!))"
            }
        }
        return nil
    }

    /// 设备 UUID（IDFV，应用供应商唯一标识）
    static var uuid: String? {
        return UIDevice.current.identifierForVendor?.uuidString
    }

    /// 是否是 App Store 正式包（基于收据判断，见 `HMAppEnvironment`）
    static var isAppStore: Bool {
        return HMAppEnvironment.isAppStore
    }

    /// 设备架构（如 `arm64`、`x86_64`，来自 `hw.machine`）
    static var deviceVersion: String {
        var size: Int = 0
        sysctlbyname("hw.machine", nil, &size, nil, 0)
        var machine = [CChar](repeating: 0, count: Int(size))
        sysctlbyname("hw.machine", &machine, &size, nil, 0)
        return String(cString: machine)
    }

    // MARK: - 运行环境

    /// 是否 Debug 编译包
    static var isDebug: Bool {
        #if DEBUG
            return true
        #else
            return false
        #endif
    }

    /// 是否 Release 编译包
    static var isRelease: Bool {
        #if DEBUG
            return false
        #else
            return true
        #endif
    }

    /// 是否运行在模拟器
    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
            return true
        #else
            return false
        #endif
    }

    /// 是否运行在真机
    static var isDevice: Bool {
        #if targetEnvironment(simulator)
            return false
        #else
            return true
        #endif
    }

    /// 是否 TestFlight（含沙盒内购测试）渠道包
    static var isInTestFlight: Bool {
        return Bundle.main.appStoreReceiptURL?.path.contains("sandboxReceipt") == true
    }

    // MARK: - 屏幕参数

    /// 当前屏幕方向；无前台场景时返回 `.portrait`
    static var screenOrientation: UIInterfaceOrientation {
        let scene = UIApplication.shared.connectedScenes
            .first { scene in
                scene.activationState == .foregroundActive || scene.activationState == .foregroundInactive
            } as? UIWindowScene
        return scene?.interfaceOrientation ?? .portrait
    }

    /// 屏幕宽度（当前方向下的宽度；需要固定竖屏宽度请用 ``portraitWidth``）
    static var screenWidth: CGFloat {
        return UIScreen.main.bounds.size.width
    }

    /// 屏幕高度（当前方向下的高度；需要固定竖屏高度请用 ``portraitHeight``）
    static var screenHeight: CGFloat {
        return UIScreen.main.bounds.size.height
    }

    /// 竖屏宽度（宽高中的较小值，不随方向变化）
    static var portraitWidth: CGFloat {
        return min(UIScreen.main.bounds.size.width, UIScreen.main.bounds.size.height)
    }

    /// 竖屏高度（宽高中的较大值，不随方向变化）
    static var portraitHeight: CGFloat {
        return max(UIScreen.main.bounds.size.width, UIScreen.main.bounds.size.height)
    }

    /// 底部安全区高度（Home Indicator），无前台场景时为 0
    static var safeAreaBottom: CGFloat {
        guard let windowScene = UIApplication.shared.connectedScenes
            .first(where: { scene in
                scene.activationState == .foregroundActive || scene.activationState == .foregroundInactive
            }) as? UIWindowScene,
            let window = windowScene.windows.first else {
            return 0
        }
        return window.safeAreaInsets.bottom
    }

    /// 顶部状态栏高度，无前台场景时为 0
    static var screenStatusBarHeight: CGFloat {
        guard let windowScene = UIApplication.shared.connectedScenes
            .first(where: { scene in
                scene.activationState == .foregroundActive || scene.activationState == .foregroundInactive
            }) as? UIWindowScene,
            let manager = windowScene.statusBarManager else {
            return 0
        }
        return manager.statusBarFrame.height
    }

    /// 不含状态栏的屏幕高度（``portraitHeight`` - 状态栏高度）
    static var screenHeightWithoutStatusBar: CGFloat {
        return portraitHeight - screenStatusBarHeight
    }

    /// 当前地区的本地化名称（如 `"中国"`），取不到时返回 `nil`
    static var currentRegion: String? {
        guard let code = Locale.current.regionCode else { return nil }
        return Locale.current.localizedString(forRegionCode: code)
    }

    // MARK: - 系统截屏监听

    /// 监听系统截屏事件（主队列回调）
    ///
    /// - Important: 返回的观察者 token 必须在不再需要时通过
    ///   `NotificationCenter.default.removeObserver(token)` 移除，
    ///   否则闭包及其捕获对象会一直常驻，重复注册会导致一次截屏触发多次回调。
    /// - Parameter action: 截屏后的回调闭包
    /// - Returns: 观察者 token，用于移除监听
    @discardableResult
    static func detectScreenShot(_ action: @escaping () -> Void) -> NSObjectProtocol {
        let mainQueue = OperationQueue.main
        return NotificationCenter.default.addObserver(forName: UIApplication.userDidTakeScreenshotNotification, object: nil, queue: mainQueue) { _ in
            // executes after screenshot
            action()
        }
    }

    // MARK: - 系统能力

    /// 拨打电话
    ///
    /// - Note: 号码会先过滤为纯数字；使用系统公开的 `tel://` scheme，避免私有 `telprompt://` 的审核风险
    /// - Parameters:
    ///   - phoneNum: 电话号码（可含 `-`、空格等分隔符）
    ///   - completionHandle: 唤起结果回调：`true` 表示系统已受理拨号请求，`false` 表示号码为空或无法打开
    static func call(phoneNum: String, completionHandle: ((Bool) -> Void)?) {
        // 清理号码：只保留数字
        let cleanPhone = phoneNum.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        guard !cleanPhone.isEmpty, let url = URL(string: "tel://\(cleanPhone)") else {
            completionHandle?(false)
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: completionHandle)
    }

    /// 复制文本到系统剪贴板
    ///
    /// - Note: 测试宿主或无剪贴板服务的环境下写入可能不生效
    static func paste(text: String) {
        let paste = UIPasteboard.general
        paste.string = text
    }

    /// 获取当前连接的 Wi-Fi SSID
    ///
    /// - Note: iOS 13+ 需要定位权限及 Access WiFi Information 能力；iOS 14 起 `CNCopyCurrentNetworkInfo` 已废弃，拿不到时返回空字符串
    /// - Returns: SSID，获取失败时返回 `""`
    static func getUsedSSID() -> String {
        guard let interfaces = CNCopySupportedInterfaces() as? [String] else {
            return ""
        }
        for interface in interfaces {
            if let info = CNCopyCurrentNetworkInfo(interface as CFString) as? [String: Any],
               let ssid = info["SSID"] as? String {
                return ssid
            }
        }
        return ""
    }

    // MARK: - keyWindow

    /// 获取前台场景的 keyWindow，无前台场景时返回 `nil`
    static func keywindow() -> UIWindow? {
        guard let scene = UIApplication.shared.connectedScenes
            .first(where: { scene in
                scene.activationState == .foregroundActive || scene.activationState == .foregroundInactive
            }) as? UIWindowScene else {
            return nil
        }
        // iOS15+推荐：遍历windows找isKeyWindow，兼容新旧系统
        return scene.windows.first { $0.isKeyWindow }
    }
}
