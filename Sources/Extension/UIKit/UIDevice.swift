//
//  UIDevice.swift
//  HMCoreKit
//
//  UIDevice 扩展：屏幕旋转、设备信息与机型识别
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIDevice {
    // MARK: - 屏幕旋转

    /// 强制屏幕旋转
    ///
    /// - Note:
    ///   - iOS 16+ 使用公开 API `requestGeometryUpdate`；
    ///   - iOS 15 没有公开的强制旋转 API，仅触发系统按当前支持方向重新计算；
    ///   - 找不到前台窗口场景时不做任何处理。
    /// - Parameter orientation: 目标方向，`.unknown` 会被忽略
    func hm_forceRotateOrientation(orientation: UIInterfaceOrientation) {
        guard orientation != .unknown else { return }
        // 优先取当前活跃的窗口场景，其次取非活跃的前台场景
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive })
            ?? scenes.first(where: { $0.activationState == .foregroundInactive }) else {
            return
        }
        if #available(iOS 16.0, *) {
            let mask: UIInterfaceOrientationMask
            switch orientation {
            case .portrait:
                mask = .portrait
            case .portraitUpsideDown:
                mask = .portraitUpsideDown
            case .landscapeLeft:
                mask = .landscapeLeft
            case .landscapeRight:
                mask = .landscapeRight
            case .unknown:
                return
            @unknown default:
                return
            }
            scene.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask)) { error in
                HM.logger(title: "屏幕旋转失败", content: error.localizedDescription)
            }
        } else {
            // iOS 15 没有公开的强制旋转 API，只能让系统按当前支持方向重新旋转
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }

    // MARK: - 设备判断

    /// 当前设备是否是 iPad
    static func hm_isPad() -> Bool {
        return UIDevice.current.userInterfaceIdiom == UIUserInterfaceIdiom.pad
    }

    /// 当前设备是否是 iPhone
    static func hm_isPhone() -> Bool {
        return UIDevice.current.userInterfaceIdiom == UIUserInterfaceIdiom.phone
    }

    // MARK: - 系统信息

    /// 设备系统首选语言（如 `zh-Hans-CN`、`en-US`），取不到时返回 `"en"`
    ///
    /// - Note: 取 `Locale.preferredLanguages`（用户系统语言），而非 App 的可用本地化语言
    static func hm_deviceLanguage() -> String {
        // Bundle.main.preferredLocalizations 是 App 的可用语言且可能为空数组，
        // 设备系统语言应取 Locale.preferredLanguages
        return Locale.preferredLanguages.first ?? "en"
    }

    /// 设备名称（用户在设置中填写的名称）
    static func hm_deviceName() -> String {
        return UIDevice.current.name
    }

    /// 系统版本号的 Float 形式（如 `"17.2.1"` 会转为 `17.2`，只适合粗略比较）
    static func hm_systemFloatVersion() -> Float {
        return (hm_systemVersion() as NSString).floatValue
    }

    /// 系统版本号字符串（如 `"17.2.1"`）
    static func hm_systemVersion() -> String {
        return UIDevice.current.systemVersion
    }

    /// 系统名称（如 `"iOS"`）
    static func hm_systemName() -> String {
        return UIDevice.current.systemName
    }

    /// 应用供应商唯一标识（IDFV）；同一供应商的 App 在同一设备上保持一致，取不到时返回 `nil`
    static func hm_uuid() -> String? {
        return UIDevice.current.identifierForVendor?.uuidString
    }

    // MARK: - 机型识别

    /// 设备型号名称（如 `"iPhone 14 Pro"`）；模拟器返回 `"Simulator"`，未收录的新机型返回原始标识符（如 `"iPhone19,2"`）
    ///
    /// - Note: 机型映射表需要随新设备发布持续补充
    static var hm_modelName: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        switch identifier {
        case "iPod1,1": return "iPod Touch 1"
        case "iPod2,1": return "iPod Touch 2"
        case "iPod3,1": return "iPod Touch 3"
        case "iPod4,1": return "iPod Touch 4"
        case "iPod5,1": return "iPod Touch (5 Gen)"
        case "iPod7,1": return "iPod Touch 6"
        case "iPod9,1": return "iPod Touch 7"
        case "iPhone3,1", "iPhone3,2", "iPhone3,3": return "iPhone 4"
        case "iPhone4,1": return "iPhone 4s"
        case "iPhone5,1": return "iPhone 5"
        case "iPhone5,2": return "iPhone 5 (GSM+CDMA)"
        case "iPhone5,3": return "iPhone 5c (GSM)"
        case "iPhone5,4": return "iPhone 5c (GSM+CDMA)"
        case "iPhone6,1": return "iPhone 5s (GSM)"
        case "iPhone6,2": return "iPhone 5s (GSM+CDMA)"
        case "iPhone7,2": return "iPhone 6"
        case "iPhone7,1": return "iPhone 6 Plus"
        case "iPhone8,1": return "iPhone 6s"
        case "iPhone8,2": return "iPhone 6s Plus"
        case "iPhone8,4": return "iPhone SE"
        case "iPhone9,1": return "国行、日版、港行iPhone 7"
        case "iPhone9,2": return "港行、国行iPhone 7 Plus"
        case "iPhone9,3": return "美版、台版iPhone 7"
        case "iPhone9,4": return "美版、台版iPhone 7 Plus"
        case "iPhone10,1", "iPhone10,4": return "iPhone 8"
        case "iPhone10,2", "iPhone10,5": return "iPhone 8 Plus"
        case "iPhone10,3", "iPhone10,6": return "iPhone X"
        case "iPhone11,8": return "iPhone XR"
        case "iPhone11,2": return "iPhone XS"
        case "iPhone11,4", "iPhone11,6": return "iPhone XS Max"
        case "iPhone12,1": return "iPhone 11"
        case "iPhone12,3": return "iPhone 11 Pro"
        case "iPhone12,5": return "iPhone 11 Pro Max"
        case "iPhone12,8": return "iPhone SE (2nd Gen)"
        case "iPhone13,1": return "iPhone 12 mini"
        case "iPhone13,2": return "iPhone 12"
        case "iPhone13,3": return "iPhone 12 Pro"
        case "iPhone13,4": return "iPhone 12 Pro Max"
        case "iPhone14,2": return "iPhone 13 Pro"
        case "iPhone14,3": return "iPhone 13 Pro Max"
        case "iPhone14,4": return "iPhone 13 mini"
        case "iPhone14,5": return "iPhone 13"
        case "iPhone14,6": return "iPhone SE (3rd Gen)"
        case "iPhone14,7": return "iPhone 14"
        case "iPhone14,8": return "iPhone 14 Plus"
        case "iPhone15,2": return "iPhone 14 Pro"
        case "iPhone15,3": return "iPhone 14 Pro Max"
        case "iPhone15,4": return "iPhone 15"
        case "iPhone15,5": return "iPhone 15 Plus"
        case "iPhone16,1": return "iPhone 15 Pro"
        case "iPhone16,2": return "iPhone 15 Pro Max"
        case "iPhone17,1": return "iPhone 16 Pro"
        case "iPhone17,2": return "iPhone 16 Pro Max"
        case "iPhone17,3": return "iPhone 16"
        case "iPhone17,4": return "iPhone 16 Plus"
        case "iPhone17,5": return "iPhone 16e"
        case "iPhone18,1": return "iPhone 17 Pro"
        case "iPhone18,2": return "iPhone 17 Pro Max"
        case "iPhone18,3": return "iPhone 17"
        case "iPhone18,4": return "iPhone Air"
        case "iPhone18,5": return "iPhone 17e"
        case "iPhone19,2": return "iPhone 18 Pro"
        case "iPhone19,3", "iPhone19,7": return "iPhone 18 Pro Max"
        case "iPhone19,4": return "iPhone Duo"
        case "iPad1,1": return "iPad"
        case "iPad1,2": return "iPad 3G"
        case "iPad2,1", "iPad2,2", "iPad2,3", "iPad2,4": return "iPad 2"
        case "iPad2,5", "iPad2,6", "iPad2,7": return "iPad Mini"
        case "iPad3,1", "iPad3,2", "iPad3,3": return "iPad 3"
        case "iPad3,4", "iPad3,5", "iPad3,6": return "iPad 4"
        case "iPad4,1", "iPad4,2", "iPad4,3": return "iPad Air"
        case "iPad4,4", "iPad4,5", "iPad4,6": return "iPad Mini 2"
        case "iPad4,7", "iPad4,8", "iPad4,9": return "iPad Mini 3"
        case "iPad5,1", "iPad5,2": return "iPad Mini 4"
        case "iPad5,3", "iPad5,4": return "iPad Air 2"
        case "iPad6,3", "iPad6,4": return "iPad Pro 9.7"
        case "iPad6,7", "iPad6,8": return "iPad Pro 12.9"
        case "iPad6,11", "iPad6,12": return "iPad 5"
        case "iPad7,1", "iPad7,2": return "iPad Pro 12.9 (2nd Gen)"
        case "iPad7,3", "iPad7,4": return "iPad Pro 10.5"
        case "iPad7,5", "iPad7,6": return "iPad 6"
        case "iPad7,11", "iPad7,12": return "iPad 7"
        case "iPad8,1", "iPad8,2", "iPad8,3", "iPad8,4": return "iPad Pro 11 (1st Gen)"
        case "iPad8,5", "iPad8,6", "iPad8,7", "iPad8,8": return "iPad Pro 12.9 (3rd Gen)"
        case "iPad8,9", "iPad8,10": return "iPad Pro 11 (2nd Gen)"
        case "iPad8,11", "iPad8,12": return "iPad Pro 12.9 (4th Gen)"
        case "iPad11,1", "iPad11,2": return "iPad Mini 5"
        case "iPad11,3", "iPad11,4": return "iPad Air 3"
        case "iPad11,6", "iPad11,7": return "iPad 8"
        case "iPad12,1", "iPad12,2": return "iPad 9"
        case "iPad13,1", "iPad13,2": return "iPad Air 4"
        case "iPad13,4", "iPad13,5", "iPad13,6", "iPad13,7": return "iPad Pro 11 (3rd Gen)"
        case "iPad13,8", "iPad13,9", "iPad13,10", "iPad13,11": return "iPad Pro 12.9 (5th Gen)"
        case "iPad13,16", "iPad13,17": return "iPad Air 5"
        case "iPad13,18", "iPad13,19": return "iPad 10"
        case "iPad14,1", "iPad14,2": return "iPad Mini 6"
        case "iPad14,3", "iPad14,4": return "iPad Pro 11 (4th Gen, M2)"
        case "iPad14,5", "iPad14,6": return "iPad Pro 12.9 (6th Gen, M2)"
        case "iPad14,8", "iPad14,9": return "iPad Air 11 (M2)"
        case "iPad14,10", "iPad14,11": return "iPad Air 13 (M2)"
        case "iPad15,3", "iPad15,4": return "iPad Air 11 (M3)"
        case "iPad15,5", "iPad15,6": return "iPad Air 13 (M3)"
        case "iPad15,7", "iPad15,8": return "iPad (A16)"
        case "iPad16,1", "iPad16,2": return "iPad Mini 7 (A17 Pro)"
        case "iPad16,3", "iPad16,4": return "iPad Pro 11 (M4)"
        case "iPad16,5", "iPad16,6": return "iPad Pro 13 (M4)"
        case "iPad16,8", "iPad16,9": return "iPad Air 11 (M4)"
        case "iPad16,10", "iPad16,11": return "iPad Air 13 (M4)"
        case "iPad17,1", "iPad17,2": return "iPad Pro 11 (M5)"
        case "iPad17,3", "iPad17,4": return "iPad Pro 13 (M5)"
        case "AppleTV2,1": return "Apple TV 2"
        case "AppleTV3,1", "AppleTV3,2": return "Apple TV 3"
        case "AppleTV5,3": return "Apple TV 4"
        case "AppleTV6,2": return "Apple TV 4K (1st Gen)"
        case "AppleTV11,1": return "Apple TV 4K (2nd Gen)"
        case "AppleTV14,1": return "Apple TV 4K (3rd Gen)"
        case "i386", "x86_64", "arm64": return "Simulator"
        default: return identifier
        }
    }
}
