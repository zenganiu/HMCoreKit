//
//  Ex_UITableView.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/24.
//  Copyright © 2019 huimin. All rights reserved.
//

import UIKit

public extension UITableView {
    // MARK: - TableView是否为空

    /// TableView是否为空
    var hm_isEmpty: Bool {
        return hm_lastSectionWithRows == nil
    }

    // MARK: - TableView指定分区是否为空

    /// TableView指定分区是否为空（section 越界时视为空，避免 UIKit 抛异常）
    func hm_isEmpty(section: Int) -> Bool {
        guard section >= 0, section < self.numberOfSections else { return true }
        return self.numberOfRows(inSection: section) == 0
    }

    // MARK: - TableView最后分区索引

    /// TableView最后分区索引
    var hm_lastSection: Int? {
        if self.numberOfSections > 0 {
            return self.numberOfSections - 1
        }
        return nil
    }

    // MARK: - TableView最后一个不为零的section索引

    /// TableView最后一个不为零的section索引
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

    // MARK: - TableView第一个不为零的section索引

    /// TableView第一个不为零的section索引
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

    // MARK: - 加载分区数据

    /// 加载分区数据
    func hm_reload(section: Int, with: UITableView.RowAnimation) {
        if let last = hm_lastSection, last >= section {
            self.reloadSections(IndexSet(integer: section), with: with)
        }
    }

    // MARK: - 加载分区数据

    /// 加载分区数据（自动过滤越界的 section）
    func hm_reload(sections: Int..., with: UITableView.RowAnimation) {
        let valid = sections.filter { $0 >= 0 && $0 < self.numberOfSections }
        guard !valid.isEmpty else { return }
        self.reloadSections(IndexSet(valid), with: with)
    }

    // MARK: - 加载某一行数据

    /// 加载某一行数据（自动过滤越界的 IndexPath）
    func hm_reload(row: IndexPath..., with: UITableView.RowAnimation) {
        let valid = row.filter {
            $0.section >= 0 && $0.section < self.numberOfSections
                && $0.row >= 0 && $0.row < self.numberOfRows(inSection: $0.section)
        }
        guard !valid.isEmpty else { return }
        self.reloadRows(at: valid, with: with)
    }
}

// MARK: - Cell注册

public extension UITableView {
    // MARK: - 类方式注册Cell

    /// 类方式注册Cell
    func hm_registerCellClass<T: UITableViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forCellReuseIdentifier: identifier)
    }

    // MARK: - Nib方式注册Cell

    /// Nib方式注册Cell
    func hm_registerCellNib<T: UITableViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forCellReuseIdentifier: identifier)
    }

    // MARK: - 类方式注册表头、表尾

    /// 类方式注册表头、表尾
    func hm_registerHeaderFooterViewClass<T: UITableViewHeaderFooterView>(_ viewClass: T.Type) {
        let identifier = HM.className(viewClass)
        self.register(viewClass, forHeaderFooterViewReuseIdentifier: identifier)
    }

    // MARK: - Nib方式注册表头、表尾

    /// Nib方式注册表头、表尾
    func hm_registerHeaderFooterViewNib<T: UITableViewHeaderFooterView>(_ viewClass: T.Type) {
        let identifier = HM.className(viewClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forHeaderFooterViewReuseIdentifier: identifier)
    }

    // MARK: - 获取重用cell, 注册的cell的标识符必须是类名

    /// 获取重用cell, 注册的cell的标识符必须是类名
    /// - Parameters:
    ///   - cellClass: cell类
    ///   - indexPath: 索引
    /// - Returns: Cell
    func hm_dequeueReusableCell<T: UITableViewCell>(cellClass: T.Type, indexPath: IndexPath) -> T {
        if let cell = self.dequeueReusableCell(withIdentifier: T.hm_className, for: indexPath) as? T {
            return cell
        }
        // 未注册或类型不匹配时静默返回新 cell 会让布局异常难以排查，Debug 下直接断言暴露
        assertionFailure("HMCoreKit: \(T.hm_className) dequeue 失败，请先调用 hm_registerCellClass/hm_registerCellNib 注册")
        return T()
    }
}
