//
//  Ex_UITextField.swift
//  HMCoreKit
//
//  Created by huimin on 2019/10/10.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

private var HMTextFieldLimitLengthKey: UInt8 = 0

public extension UITextField {

    /// 限制字符长度
    ///
    /// 用关联对象保存长度（不再占用 tag）；重复调用只更新长度，不会重复注册事件；
    /// 拼音等输入法组词（markedText）期间不截断，避免打断中文输入。
    /// - Parameter length: 字符长度
    func hm_limitLength(length: Int) {
        objc_setAssociatedObject(self, &HMTextFieldLimitLengthKey, length, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        // 重复调用只更新长度，避免 editingChanged 被重复响应
        removeTarget(self, action: #selector(tfDidChange), for: .editingChanged)
        addTarget(self, action: #selector(tfDidChange), for: .editingChanged)
    }

    private var hm_limitLengthValue: Int? {
        objc_getAssociatedObject(self, &HMTextFieldLimitLengthKey) as? Int
    }

    @objc private func tfDidChange(textField: UITextField) {
        guard let limit = textField.hm_limitLengthValue, let text = textField.text else { return }
        // 输入法组词中的文本（markedText）不参与截断，等候选上屏后再限制
        if let markedRange = textField.markedTextRange,
           textField.position(from: markedRange.start, offset: 0) != nil {
            return
        }
        if text.count > limit {
            textField.text = text.hm_subString(start: 0, length: limit)
        }
    }
}
