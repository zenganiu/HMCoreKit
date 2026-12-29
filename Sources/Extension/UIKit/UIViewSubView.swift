//
//  UIViewSubView.swift
//  HMCoreKit
//
//  UIView 扩展：子视图管理、尺寸自适应与居中布局（部分实现参考 EZSwiftExtensions）
//  Created by huimin on 2019/10/11.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIView {
    // MARK: - 子视图增删

    /// 按数组顺序添加多个子视图
    ///
    /// - Parameter views: 子视图数组，后面的视图会盖在前面的视图之上
    func hm_addSubviews(_ views: [UIView]) {
        views.forEach { [weak self] eachView in
            self?.addSubview(eachView)
        }
    }

    /// 按参数顺序添加多个子视图（可变参数版本）
    func hm_addSubviews(_ views: UIView...) {
        hm_addSubviews(views)
    }

    /// 移除所有子视图
    func hm_removeSubviews() {
        for subview in subviews {
            subview.removeFromSuperview()
        }
    }

    // MARK: - 尺寸自适应

    /// 调整自身尺寸，使其刚好容纳所有子视图（取子视图最大右缘与下缘）
    func hm_resizeToFitSubviews() {
        var width: CGFloat = 0
        var height: CGFloat = 0
        for someView in subviews {
            let aView = someView
            let newWidth = aView.hm_x + aView.hm_width
            let newHeight = aView.hm_y + aView.hm_height
            width = max(width, newWidth)
            height = max(height, newHeight)
        }
        frame = CGRect(x: hm_x, y: hm_y, width: width, height: height)
    }

    /// 调整自身尺寸以容纳子视图，忽略指定 tag 的子视图
    ///
    /// - Parameter tagsToIgnore: 需要忽略的 tag 列表
    func hm_resizeToFitSubviews(_ tagsToIgnore: [Int]) {
        var width: CGFloat = 0
        var height: CGFloat = 0
        for someView in subviews {
            let aView = someView
            if !tagsToIgnore.contains(someView.tag) {
                let newWidth = aView.hm_x + aView.hm_width
                let newHeight = aView.hm_y + aView.hm_height
                width = max(width, newWidth)
                height = max(height, newHeight)
            }
        }
        frame = CGRect(x: hm_x, y: hm_y, width: width, height: height)
    }

    /// 调用 `sizeToFit` 后保持高度不变，仅调整宽度
    func hm_resizeToFitWidth() {
        let currentHeight = hm_height
        sizeToFit()
        frame.hm_height = currentHeight
    }

    /// 调用 `sizeToFit` 后保持宽度不变，仅调整高度
    func hm_resizeToFitHeight() {
        let currentWidth = hm_width
        sizeToFit()
        frame.hm_width = currentWidth
    }

    // MARK: - 边缘偏移计算（只计算，不修改 frame）

    /// 左边缘向左偏移后的 X 坐标，即 `hm_left - offset`
    func hm_leftOffset(_ offset: CGFloat) -> CGFloat {
        return hm_left - offset
    }

    /// 右边缘向右偏移后的 X 坐标，即 `hm_right + offset`
    func hm_rightOffset(_ offset: CGFloat) -> CGFloat {
        return hm_right + offset
    }

    /// 上边缘向上偏移后的 Y 坐标，即 `hm_top - offset`
    func hm_topOffset(_ offset: CGFloat) -> CGFloat {
        return hm_top - offset
    }

    /// 下边缘向下偏移后的 Y 坐标，即 `hm_bottom + offset`
    func hm_bottomOffset(_ offset: CGFloat) -> CGFloat {
        return hm_bottom + offset
    }

    /// 宽度减去偏移量后的值，即 `hm_width - offset`
    func hm_alignRight(_ offset: CGFloat) -> CGFloat {
        return hm_width - offset
    }

    // MARK: - 纵向排列

    /// 计算可见子视图纵向排列的总高度，可选择同时重排子视图
    ///
    /// - Parameters:
    ///   - reorder: 为 `true` 时按数组顺序把子视图依次纵向排列（保持各自 x、宽高）
    ///   - tagsToIgnore: 需要忽略的 tag 列表；隐藏的子视图始终被跳过
    /// - Returns: 所有参与计算的子视图高度之和
    func hm_reorderSubViews(_ reorder: Bool = false, tagsToIgnore: [Int] = []) -> CGFloat {
        var currentHeight: CGFloat = 0
        for someView in subviews {
            if !tagsToIgnore.contains(someView.tag) && !someView.isHidden {
                if reorder {
                    let aView = someView
                    aView.frame = CGRect(x: aView.frame.origin.x, y: currentHeight, width: aView.frame.width, height: aView.frame.height)
                }
                currentHeight += someView.frame.height
            }
        }
        return currentHeight
    }

    // MARK: - 父视图居中

    /// 在父视图中水平居中（修改 frame，非 Auto Layout）
    ///
    /// - Note: 没有父视图时 Debug 下触发断言，Release 下不做处理
    func hm_centerXInSuperView() {
        guard let parentView = superview else {
            assertionFailure("Error: The view \(self) doesn't have a superview")
            return
        }
        hm_x = parentView.hm_width / 2 - hm_width / 2
    }

    /// 在父视图中垂直居中（修改 frame，非 Auto Layout）
    ///
    /// - Note: 没有父视图时 Debug 下触发断言，Release 下不做处理
    func hm_centerYInSuperView() {
        guard let parentView = superview else {
            assertionFailure("Error: The view \(self) doesn't have a superview")
            return
        }
        hm_y = parentView.hm_height / 2 - hm_height / 2
    }

    /// 在父视图中水平且垂直居中（修改 frame，非 Auto Layout）
    func hm_centerInSuperView() {
        hm_centerXInSuperView()
        hm_centerYInSuperView()
    }
}
