//
//  Ex_UIScrollView.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UIScrollView {
    
    /// 长截图（包含完整 contentSize；截图前会临时把 contentOffset 归零，结束后恢复）
    var hm_snapshot: UIImage? {
        // Original Source: https://gist.github.com/thestoics/1204051
        guard contentSize.width > 0, contentSize.height > 0 else { return nil }
        UIGraphicsBeginImageContextWithOptions(self.contentSize, false, 0)
        defer {
            UIGraphicsEndImageContext()
        }
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        let previousFrame = self.frame
        let previousOffset = self.contentOffset
        // 不归零 contentOffset 时，滚动过的列表只能截到当前可视位置之后的内容
        self.contentOffset = .zero
        self.frame = CGRect(origin: self.frame.origin, size: self.contentSize)
        self.layer.render(in: context)
        self.frame = previousFrame
        self.contentOffset = previousOffset
        return UIGraphicsGetImageFromCurrentImageContext()
    }

}
