//
//  Ex_UICollectionView.swift
//  HMCoreKit
//
//  Created by huimin on 2019/9/26.
//  Copyright © 2019 huimin. All rights reserved.
//
import UIKit

public extension UICollectionView {
    // MARK: - 类方式注册Cell

    /// 类方式注册Cell
    func hm_registerCellClass<T: UICollectionViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forCellWithReuseIdentifier: identifier)
    }

    // MARK: - Nib方式注册Cell

    /// Nib方式注册Cell
    func hm_registerCellNib<T: UICollectionViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forCellWithReuseIdentifier: identifier)
    }

    // MARK: - Nib方式注册Header

    /// Nib方式注册Header
    func hm_registerHeaderCellNib<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: identifier)
    }

    // MARK: - 类方式注册Header

    /// 类方式注册Header
    func hm_registerHeaderCellClass<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: identifier)
    }

    // MARK: - Nib方式注册Footer

    /// Nib方式注册Footer
    func hm_registerFooterCellNib<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: identifier)
    }

    // MARK: - 类方式注册Footer

    /// 类方式注册Footer
    func hm_registerFooterCellClass<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: identifier)
    }

    // MARK: - 获取cell, 注册Cell的标识符必须类名

    /// 获取cell, 注册Cell的标识符必须类名
    /// - Parameters:
    ///   - cellClass: Cell类
    ///   - indexPath: 索引
    /// - Returns: Cell
    func hm_dequeueReusableCell<T: UICollectionViewCell>(cellClass: T.Type, indexPath: IndexPath) -> T {
        if let cell = self.dequeueReusableCell(withReuseIdentifier: T.hm_className, for: indexPath) as? T {
            return cell
        }
        // Debug 下直接断言暴露未注册/类型不匹配，避免静默返回不在重用池中的 cell
        assertionFailure("HMCoreKit: \(T.hm_className) dequeue 失败，请先调用 hm_registerCellClass/hm_registerCellNib 注册")
        return T()
    }
}
