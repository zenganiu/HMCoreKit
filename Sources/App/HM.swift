//
//  HM.swift
//  HMCoreKit
//
//  全局入口：日志、顶层控制器、延迟执行与屏幕尺寸常量
//  Created by huimin on 2019/10/12.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

/// HMCoreKit 全局入口，统一使用 `HM` 前缀访问全局函数与常量
public enum HM {
    /// 是否始终输出日志；为 `false` 时仅 Debug 包输出（见 ``logger(file:function:line:title:content:)``）
    public static var isAlwaysLogger: Bool = false
}

public extension HM {
    // MARK: - 顶层控制器

    /// 查找当前正在显示的最顶层控制器
    ///
    /// 从 keyWindow 的根控制器出发，依次向下查找 `presentedViewController`、
    /// 导航栈顶控制器、TabBar 选中控制器
    ///
    /// - Returns: 顶层控制器；没有 keyWindow 或根控制器时返回 `nil`
    static func topVC() -> UIViewController? {
        // 获取根视图控制器
        guard let window = HMApp.keywindow(), let rootVC = window.rootViewController else {
            return nil
        }
        // 查找最顶层的VC
        var topVC = rootVC
        while true {
            if let vc = topVC.presentedViewController {
                topVC = vc
            } else if let vc = (topVC as? UINavigationController)?.topViewController {
                topVC = vc
            } else if let vc = (topVC as? UITabBarController)?.selectedViewController {
                topVC = vc
            } else {
                break
            }
        }
        return topVC
    }

    // MARK: - 类名

    /// 获取类名字符串（不含模块名前缀），失败返回空字符串
    static func className(_ aClass: AnyClass) -> String {
        guard let name = NSStringFromClass(aClass).components(separatedBy: ".").last else {
            return ""
        }
        return name
    }

    // MARK: - 日志

    /// 打印日志（含时间、文件、函数、行号），并返回日志字符串
    ///
    /// - Note: Debug 包始终输出；Release 包仅在 ``isAlwaysLogger`` 为 `true` 时输出
    /// - Parameters:
    ///   - file: 文件名，默认 `#file`
    ///   - function: 调用函数，默认 `#function`
    ///   - line: 所在行，默认 `#line`
    ///   - title: 日志标题，默认 `"内容"`
    ///   - content: 打印内容，支持多个任意类型参数
    /// - Returns: 完整日志字符串（无论是否实际输出）
    @discardableResult
    static func logger(file: String = #file,
                       function: String = #function,
                       line: Int = #line,
                       title: String = "内容",
                       content: Any?...) -> String {
        var s: String = ""
        for item in content {
            s.append("\(item ?? "nil")\n")
        }

        let logStr = "Logger: [\(Date().hm_toString())] [\(file.hm_nsString.lastPathComponent)] [\(function)] [\(line)]\n\(title): \(s)"
        if HM.isAlwaysLogger || HMApp.isDebug {
            print(logStr)
        }
        return logStr
    }

    // MARK: - 延迟执行

    /// 在主线程异步延迟执行闭包
    ///
    /// - Parameters:
    ///   - second: 延迟秒数，负数会立刻执行
    ///   - closure: 待执行闭包
    static func dispatchDelay(_ second: Double, closure: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + second, execute: closure)
    }

    // MARK: - 地址打印

    /// 打印对象的内存地址（调试用）
    ///
    /// - Parameter values: 对象列表
    static func printAddress(values: AnyObject...) {
        var arr: [UnsafeMutableRawPointer] = []
        for value in values {
            let addr = Unmanaged.passUnretained(value).toOpaque()
            arr.append(addr)
        }
        HM.logger(title: "对象地址", content: arr)
    }

    /// 打印普通变量的内存地址（调试用）
    ///
    /// - Parameter rows: 变量指针列表（如 `withUnsafePointer(to:)` 获取）
    static func printAddress(rows: UnsafeRawPointer...) {
        var arr: [String] = []
        for row in rows {
            let p = String(format: "%018p", Int(bitPattern: row))
            arr.append(p)
        }
        HM.logger(title: "变量地址", content: arr)
    }
}

public extension HM {
    // MARK: - 屏幕与布局常量

    /// 屏幕宽度（当前方向下，等价于 `UIScreen.main.bounds.width`）
    static var width: CGFloat {
        return UIScreen.main.bounds.size.width
    }

    /// 屏幕高度（当前方向下，等价于 `UIScreen.main.bounds.height`）
    static var height: CGFloat {
        return UIScreen.main.bounds.size.height
    }

    /// 当前屏幕方向，取不到时默认为竖屏
    static var screenOrientation: UIInterfaceOrientation {
        return HMApp.screenOrientation
    }

    /// 导航栏总高度（状态栏高度 + 44）
    static var navBarH: CGFloat {
        return HMApp.screenStatusBarHeight + 44
    }

    /// 状态栏高度，无前台场景时为 0
    static var statusBarH: CGFloat {
        return HMApp.screenStatusBarHeight
    }

    /// TabBar 总高度（标准 49 + 底部安全区）
    static var tabBarH: CGFloat {
        49 + HMApp.safeAreaBottom
    }

    /// 底部安全区高度（Home Indicator 区域），无前台场景时为 0
    static var bottomH: CGFloat {
        return HMApp.safeAreaBottom
    }
}
