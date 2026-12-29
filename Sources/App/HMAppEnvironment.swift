//
//  HMAppEnvironment.swift
//  HMCoreKit
//
//  App 运行渠道判断：Debug / TestFlight / App Store
//  Created by dmcb on 2026/6/12.
//  Copyright © 2026 huimin. All rights reserved.
//

import Foundation

/// App 运行渠道（分发环境）判断
public struct HMAppEnvironment {
    /// 运行渠道
    public enum Environment {
        case debug // Xcode 直连调试、模拟器或企业证书、AdHoc 打包
        case testFlight // TestFlight 外部测试版
        case appStore // App Store 官方正式版
    }

    /// 当前 App 的运行渠道
    ///
    /// 判断依据：
    /// 1. 模拟器直接判定为 `.debug`；
    /// 2. 取不到 StoreKit 收据路径判定为 `.debug`；
    /// 3. 收据文件名为 `sandboxReceipt` 判定为 `.testFlight`（TestFlight 与沙盒内购测试一致）；
    /// 4. 其余情况判定为 `.appStore`。
    public static var current: Environment {
        // 1. 优先排除模拟器（模拟器直接判定为开发环境）
        #if targetEnvironment(simulator)
            return .debug
        #else
            // 2. 获取沙盒中 StoreKit 购买收据的 URL 路径
            guard let receiptURL = Bundle.main.appStoreReceiptURL else {
                // 如果连收据的物理路径都拿不到，说明绝非官方渠道下载，判定为 Debug
                return .debug
            }

            let receiptName = receiptURL.lastPathComponent

            // 3. 根据收据文件名判定
            // TestFlight 和沙盒内购测试的收据文件名雷打不动叫 "sandboxReceipt"
            if receiptName == "sandboxReceipt" {
                return .testFlight
            }

            // 4. 兜底策略：如果是正式打包，且不含 sandbox 关键字
            // 但为了防止本地通过某些手段伪造路径，大厂通常会在线上加上逻辑控制
            return .appStore
        #endif
    }

    /// 是否是 App Store 正式包（`current == .appStore`）
    public static var isAppStore: Bool {
        return current == .appStore
    }
}
