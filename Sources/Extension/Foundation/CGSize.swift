//
//  CGSize.swift
//  HMCoreKit
//
//  CGSize 扩展：宽高比、等比缩放与运算符（部分实现参考 SwifterSwift）
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import Foundation
import UIKit

public extension CGSize {
    // MARK: - 尺寸属性

    /// 宽高比 `width / height`，高度为 0 时返回 0
    var hm_aspectRatio: CGFloat {
        return self.height == 0 ? 0 : self.width / self.height
    }

    /// 宽度和高度中的较大值
    var hm_maxDimension: CGFloat {
        return max(self.width, self.height)
    }

    /// 宽度和高度中的较小值
    var hm_minDimension: CGFloat {
        return min(self.width, self.height)
    }
}

public extension CGSize {
    // MARK: - 等比缩放

    /// 等比缩放至完全放入目标尺寸（aspect fit）
    ///
    /// ```swift
    /// CGSize(width: 120, height: 80).hm_aspectFit(to: CGSize(width: 100, height: 50))
    /// // CGSize(width: 75, height: 50)
    /// ```
    ///
    /// - Parameter boundingSize: 目标边界尺寸
    /// - Returns: 保持宽高比、不超出边界的新尺寸
    func hm_aspectFit(to boundingSize: CGSize) -> CGSize {
        let minRatio = min(boundingSize.width / self.width, boundingSize.height / self.height)
        return CGSize(width: self.width * minRatio, height: self.height * minRatio)
    }

    /// 等比缩放至完全覆盖目标尺寸（aspect fill）
    ///
    /// ```swift
    /// CGSize(width: 20, height: 120).hm_aspectFill(to: CGSize(width: 100, height: 60))
    /// // CGSize(width: 100, height: 600)
    /// ```
    ///
    /// - Parameter boundingSize: 目标边界尺寸
    /// - Returns: 保持宽高比、至少覆盖边界的新尺寸
    func hm_aspectFill(to boundingSize: CGSize) -> CGSize {
        let maxRatio = max(boundingSize.width / self.width, boundingSize.height / self.height)
        return CGSize(width: self.width * maxRatio, height: self.height * maxRatio)
    }

    /// 宽高按相同比例缩放
    ///
    /// - Parameter scale: 缩放比例
    /// - Returns: 缩放后的新尺寸
    func hm_scale(scale: CGFloat)->CGSize{
        return CGSize(width: self.width*scale, height: self.height*scale)
    }
}

// MARK: - 运算符

public extension CGSize {
    /// 两个尺寸相加（宽高分别相加）
    static func + (lhs: CGSize, rhs: CGSize) -> CGSize {
        return CGSize(width: lhs.width + rhs.width, height: lhs.height + rhs.height)
    }

    /// 将右侧尺寸累加到左侧（宽高分别累加）
    static func += (lhs: inout CGSize, rhs: CGSize) {
        lhs.width += rhs.width
        lhs.height += rhs.height
    }

    /// 两个尺寸相减（宽高分别相减）
    static func - (lhs: CGSize, rhs: CGSize) -> CGSize {
        return CGSize(width: lhs.width - rhs.width, height: lhs.height - rhs.height)
    }

    /// 从左侧尺寸中减去右侧尺寸（宽高分别相减）
    static func -= (lhs: inout CGSize, rhs: CGSize) {
        lhs.width -= rhs.width
        lhs.height -= rhs.height
    }

    /// 两个尺寸相乘（宽高分别相乘）
    static func * (lhs: CGSize, rhs: CGSize) -> CGSize {
        return CGSize(width: lhs.width * rhs.width, height: lhs.height * rhs.height)
    }

    /// 尺寸乘以标量（宽高分别乘以 `scalar`）
    static func * (lhs: CGSize, scalar: CGFloat) -> CGSize {
        return CGSize(width: lhs.width * scalar, height: lhs.height * scalar)
    }

    /// 标量乘以尺寸（宽高分别乘以 `scalar`）
    static func * (scalar: CGFloat, rhs: CGSize) -> CGSize {
        return CGSize(width: scalar * rhs.width, height: scalar * rhs.height)
    }

    /// 将左侧尺寸与右侧尺寸相乘并回写（宽高分别相乘）
    static func *= (lhs: inout CGSize, rhs: CGSize) {
        lhs.width *= rhs.width
        lhs.height *= rhs.height
    }

    /// 将左侧尺寸乘以标量并回写（宽高分别乘以 `scalar`）
    static func *= (lhs: inout CGSize, scalar: CGFloat) {
        lhs.width *= scalar
        lhs.height *= scalar
    }
}
