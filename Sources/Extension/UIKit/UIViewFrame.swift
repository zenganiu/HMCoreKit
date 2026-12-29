//
//  UIViewFrame.swift
//  HMCoreKit
//
//  UIView 扩展：frame 各分量的便捷读写
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//
import UIKit

public extension UIView {
    // MARK: - 原点与尺寸

    /// frame 原点 X 坐标（可读写，修改时保持其余分量不变）
    var hm_x: CGFloat {
        get {
            return frame.origin.x
        } set(value) {
            frame = CGRect(x: value, y: hm_y, width: hm_width, height: hm_height)
        }
    }

    /// frame 原点 Y 坐标（可读写，修改时保持其余分量不变）
    var hm_y: CGFloat {
        get {
            return frame.origin.y
        } set(value) {
            frame = CGRect(x: hm_x, y: value, width: hm_width, height: hm_height)
        }
    }

    /// frame 宽度（可读写，修改时保持原点不变）
    var hm_width: CGFloat {
        get {
            return frame.size.width
        } set(value) {
            frame = CGRect(x: hm_x, y: hm_y, width: value, height: hm_height)
        }
    }

    /// frame 高度（可读写，修改时保持原点不变）
    var hm_height: CGFloat {
        get {
            return frame.size.height
        } set(value) {
            frame = CGRect(x: hm_x, y: hm_y, width: hm_width, height: value)
        }
    }

    /// frame 原点（可读写）
    var hm_origin: CGPoint {
        get {
            return frame.origin
        } set(value) {
            frame = CGRect(origin: value, size: frame.size)
        }
    }

    /// frame 尺寸（可读写）
    var hm_size: CGSize {
        get {
            return frame.size
        } set(value) {
            frame = CGRect(origin: frame.origin, size: value)
        }
    }

    // MARK: - 边缘坐标

    /// 左边缘 X 坐标（可读写，等价于 ``hm_x``）
    var hm_left: CGFloat {
        get {
            return hm_x
        } set(value) {
            hm_x = value
        }
    }

    /// 右边缘 X 坐标（可读写，设置时保持宽度不变、移动原点）
    var hm_right: CGFloat {
        get {
            return hm_x + hm_width
        } set(value) {
            hm_x = value - hm_width
        }
    }

    /// 上边缘 Y 坐标（可读写，等价于 ``hm_y``）
    var hm_top: CGFloat {
        get {
            return hm_y
        } set(value) {
            hm_y = value
        }
    }

    /// 下边缘 Y 坐标（可读写，设置时保持高度不变、移动原点）
    var hm_bottom: CGFloat {
        get {
            return hm_y + hm_height
        } set(value) {
            hm_y = value - hm_height
        }
    }

    // MARK: - 中心坐标

    /// 中心点 X 坐标（可读写，基于 `center` 而非 frame）
    var hm_centerX: CGFloat {
        get {
            return center.x
        } set(value) {
            center.x = value
        }
    }

    /// 中心点 Y 坐标（可读写，基于 `center` 而非 frame）
    var hm_centerY: CGFloat {
        get {
            return center.y
        } set(value) {
            center.y = value
        }
    }
}
