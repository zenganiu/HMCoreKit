//
//  BlockBarButtonItem.swift
//  HMCoreKit
//
//  支持闭包点击事件的 UIBarButtonItem
//  Created by huimin on 2020/8/9.
//  Copyright © 2020 huimin. All rights reserved.
//

import UIKit

/// 以闭包处理点击事件的 `UIBarButtonItem`
///
/// - Important: 不支持 storyboard/xib 初始化（`init(coder:)` 会触发 `fatalError`），请使用代码创建
open class BlockBarButtonItem: UIBarButtonItem {
    /// 点击事件闭包，参数为当前 item
    private var tapAction: ((UIBarButtonItem) -> Void)?

    /// 以标题创建 item
    ///
    /// - Parameters:
    ///   - title: 标题
    ///   - style: 样式
    ///   - action: 点击事件闭包
    public init(title: String?, style: UIBarButtonItem.Style, action: ((UIBarButtonItem) -> Void)?) {
        super.init()
        tapAction = action
        self.title = title
        self.style = style
        self.action = #selector(tap(sender:))
        target = self
    }

    /// 以图片创建 item
    ///
    /// - Parameters:
    ///   - image: 图片
    ///   - style: 样式
    ///   - action: 点击事件闭包
    public init(image: UIImage?, style: UIBarButtonItem.Style, action: ((UIBarButtonItem) -> Void)?) {
        super.init()
        tapAction = action
        self.image = image
        self.style = style
        self.action = #selector(tap(sender:))
        target = self
    }

    required public init?(coder: NSCoder) {
        // storyboard/xib 场景不支持闭包初始化，与系统同类组件保持一致行为
        fatalError("BlockBarButtonItem 不支持 init(coder:)，请使用 init(title:style:action:) 或 init(image:style:action:)")
    }

    @objc private func tap(sender: UIBarButtonItem) {
        tapAction?(sender)
    }
}
