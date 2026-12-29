//
//  UITableView.swift
//  HMCoreKit
//
//  UITableView 扩展：分区信息查询、安全刷新与 Cell 注册重用
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UITableView {
    // MARK: - 分区信息

    /// 是否没有任何非空分区（所有分区行数都为 0）
    var hm_isEmpty: Bool {
        return hm_lastSectionWithRows == nil
    }

    /// 指定分区是否为空
    ///
    /// - Parameter section: 分区索引；越界或为负时视为空，避免 UIKit 抛异常
    /// - Returns: 该分区行数是否为 0
    func hm_isEmpty(section: Int) -> Bool {
        guard section >= 0, section < self.numberOfSections else { return true }
        return self.numberOfRows(inSection: section) == 0
    }

    /// 最后一个分区的索引；没有分区时返回 `nil`
    ///
    /// - Note: 未设置 dataSource 时 `numberOfSections` 默认为 1，因此会返回 0
    var hm_lastSection: Int? {
        if self.numberOfSections > 0 {
            return self.numberOfSections - 1
        }
        return nil
    }

    /// 最后一个行数不为 0 的分区索引；全部为空时返回 `nil`
    var hm_lastSectionWithRows: Int? {
        if self.numberOfSections == 0 { return nil }
        var section = self.numberOfSections - 1
        if section < 0 { return nil }
        while section >= 0 {
            if self.numberOfRows(inSection: section) != 0 { return section }
            section -= 1
        }
        return nil
    }

    /// 第一个行数不为 0 的分区索引；全部为空时返回 `nil`
    var hm_firstSectionWithRows: Int? {
        if self.numberOfSections == 0 { return nil }
        var section = 0
        if section > self.numberOfSections - 1 { return nil }
        while section <= (self.numberOfSections - 1) {
            if self.numberOfRows(inSection: section) != 0 { return section }
            section += 1
        }
        return nil
    }

    // MARK: - 安全刷新

    /// 刷新指定分区，分区越界时不做任何处理
    ///
    /// - Parameters:
    ///   - section: 分区索引
    ///   - with: 刷新动画
    func hm_reload(section: Int, with: UITableView.RowAnimation) {
        if let last = hm_lastSection, last >= section {
            self.reloadSections(IndexSet(integer: section), with: with)
        }
    }

    /// 刷新多个分区，自动过滤越界或为负的分区
    ///
    /// - Parameters:
    ///   - sections: 分区索引列表
    ///   - with: 刷新动画
    func hm_reload(sections: Int..., with: UITableView.RowAnimation) {
        let valid = sections.filter { $0 >= 0 && $0 < self.numberOfSections }
        guard !valid.isEmpty else { return }
        self.reloadSections(IndexSet(valid), with: with)
    }

    /// 刷新多行，自动过滤越界或为负的 IndexPath
    ///
    /// - Parameters:
    ///   - row: IndexPath 列表
    ///   - with: 刷新动画
    func hm_reload(row: IndexPath..., with: UITableView.RowAnimation) {
        let valid = row.filter {
            $0.section >= 0 && $0.section < self.numberOfSections
                && $0.row >= 0 && $0.row < self.numberOfRows(inSection: $0.section)
        }
        guard !valid.isEmpty else { return }
        self.reloadRows(at: valid, with: with)
    }
}

public extension UITableView {
    // MARK: - 注册 Cell / HeaderFooter

    /// 以类名作为重用标识符，通过类方式注册 Cell
    func hm_registerCellClass<T: UITableViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forCellReuseIdentifier: identifier)
    }

    /// 以类名作为重用标识符，通过同名 Nib 注册 Cell
    ///
    /// - Important: 主 bundle 中必须存在与类同名的 `.xib` 文件
    func hm_registerCellNib<T: UITableViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forCellReuseIdentifier: identifier)
    }

    /// 以类名作为重用标识符，通过类方式注册表头/表尾视图
    func hm_registerHeaderFooterViewClass<T: UITableViewHeaderFooterView>(_ viewClass: T.Type) {
        let identifier = HM.className(viewClass)
        self.register(viewClass, forHeaderFooterViewReuseIdentifier: identifier)
    }

    /// 以类名作为重用标识符，通过同名 Nib 注册表头/表尾视图
    func hm_registerHeaderFooterViewNib<T: UITableViewHeaderFooterView>(_ viewClass: T.Type) {
        let identifier = HM.className(viewClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forHeaderFooterViewReuseIdentifier: identifier)
    }

    // MARK: - 重用 Cell

    /// 按类名标识符取出重用 Cell
    ///
    /// - Parameters:
    ///   - cellClass: Cell 类型，注册时标识符必须为类名
    ///   - indexPath: 位置
    /// - Returns: 对应类型的 Cell
    /// - Important: 未注册或类型不匹配时 Debug 下会触发断言；Release 下返回新建实例作为兜底
    func hm_dequeueReusableCell<T: UITableViewCell>(cellClass: T.Type, indexPath: IndexPath) -> T {
        if let cell = self.dequeueReusableCell(withIdentifier: T.hm_className, for: indexPath) as? T {
            return cell
        }
        // 未注册或类型不匹配时静默返回新 cell 会让布局异常难以排查，Debug 下直接断言暴露
        assertionFailure("HMCoreKit: \(T.hm_className) dequeue 失败，请先调用 hm_registerCellClass/hm_registerCellNib 注册")
        return T()
    }
}
