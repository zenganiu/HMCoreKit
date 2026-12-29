//
//  BlockBarButtonItem.swift
//  HMCoreKit
//
//  Created by huimin on 2020/8/9.
//  Copyright © 2020 huimin. All rights reserved.
//

import UIKit

open class BlockBarButtonItem: UIBarButtonItem {
    private var tapAction: ((UIBarButtonItem) -> Void)?

    public init(title: String?, style: UIBarButtonItem.Style, action: ((UIBarButtonItem) -> Void)?) {
        super.init()
        tapAction = action
        self.title = title
        self.style = style
        self.action = #selector(tap(sender:))
        target = self
    }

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
