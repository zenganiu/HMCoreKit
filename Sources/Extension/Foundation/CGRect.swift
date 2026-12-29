//
//  CGRect.swift
//  HMCoreKit
//
//  CGRect 扩展：原点、尺寸与面积的便捷读写
//  Created by huimin on 2019/9/25.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension CGRect {
    /// 原点 X 坐标（可读写，等价于 `origin.x`）
    var hm_x: CGFloat {
        get {
            return origin.x
        } set(value) {
            origin.x = value
        }
    }

    /// 原点 Y 坐标（可读写，等价于 `origin.y`）
    var hm_y: CGFloat {
        get {
            return origin.y
        } set(value) {
            origin.y = value
        }
    }

    /// 宽度（可读写，等价于 `size.width`）
    var hm_width: CGFloat {
        get {
            return size.width
        } set(value) {
            size.width = value
        }
    }

    /// 高度（可读写，等价于 `size.height`）
    var hm_height: CGFloat {
        get {
            return size.height
        } set(value) {
            size.height = value
        }
    }

    /// 面积，即 `width × height`
    var hm_area: CGFloat {
        return hm_width * hm_height
    }
}

public extension CGRect {
    /// 旧版初始化器，请改用 `init(x:y:width:height:)`
    @available(iOS, deprecated, renamed: "init(x:y:width:height:)")
    init(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat) {
        self.init(x: x, y: y, width: w, height: h)
    }
}
