//
//  UITextField.swift
//  HMCoreKit
//
//  UITextField 扩展：输入长度限制
//  Created by huimin on 2019/10/10.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

private var HMTextFieldLimitLengthKey: UInt8 = 0

public extension UITextField {
    /// 限制输入的字符长度（按 Character 计数，emoji 按 1 个字符）
    ///
    /// - Note:
    ///   - 长度通过关联对象保存，不占用 `tag`；
    ///   - 重复调用只更新长度，不会重复注册 `editingChanged` 事件；
    ///   - 拼音等输入法组词（markedText）期间不截断，避免打断中文输入。
    /// - Parameter length: 最大字符数
    func hm_limitLength(length: Int) {
        objc_setAssociatedObject(self, &HMTextFieldLimitLengthKey, length, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        // 重复调用只更新长度，避免 editingChanged 被重复响应
        removeTarget(self, action: #selector(tfDidChange), for: .editingChanged)
        addTarget(self, action: #selector(tfDidChange), for: .editingChanged)
    }

    /// 关联对象中保存的最大字符数
    private var hm_limitLengthValue: Int? {
        objc_getAssociatedObject(self, &HMTextFieldLimitLengthKey) as? Int
    }

    /// 文本变化回调：超过限制时截断，组词阶段跳过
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
