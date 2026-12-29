//
//  UICollectionView.swift
//  HMCoreKit
//
//  UICollectionView 扩展：以类名为标识符的注册与重用
//  Created by huimin on 2019/9/26.
//  Copyright © 2019 huimin. All rights reserved.
//
import UIKit

public extension UICollectionView {
    // MARK: - 注册 Cell

    /// 以类名作为重用标识符，通过类方式注册 Cell
    func hm_registerCellClass<T: UICollectionViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forCellWithReuseIdentifier: identifier)
    }

    /// 以类名作为重用标识符，通过同名 Nib 注册 Cell
    ///
    /// - Important: 主 bundle 中必须存在与类同名的 `.xib` 文件
    func hm_registerCellNib<T: UICollectionViewCell>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forCellWithReuseIdentifier: identifier)
    }

    // MARK: - 注册 Header / Footer

    /// 以类名作为重用标识符，通过同名 Nib 注册 section Header
    func hm_registerHeaderCellNib<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: identifier)
    }

    /// 以类名作为重用标识符，通过类方式注册 section Header
    func hm_registerHeaderCellClass<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: identifier)
    }

    /// 以类名作为重用标识符，通过同名 Nib 注册 section Footer
    func hm_registerFooterCellNib<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        let nib = UINib(nibName: identifier, bundle: nil)
        self.register(nib, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: identifier)
    }

    /// 以类名作为重用标识符，通过类方式注册 section Footer
    func hm_registerFooterCellClass<T: UICollectionReusableView>(_ cellClass: T.Type) {
        let identifier = HM.className(cellClass)
        self.register(cellClass, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: identifier)
    }

    // MARK: - 重用 Cell

    /// 按类名标识符取出重用 Cell
    ///
    /// - Parameters:
    ///   - cellClass: Cell 类型，注册时标识符必须为类名
    ///   - indexPath: 位置
    /// - Returns: 对应类型的 Cell
    /// - Important: 未注册或类型不匹配时 Debug 下会触发断言；Release 下返回新建实例作为兜底
    func hm_dequeueReusableCell<T: UICollectionViewCell>(cellClass: T.Type, indexPath: IndexPath) -> T {
        if let cell = self.dequeueReusableCell(withReuseIdentifier: T.hm_className, for: indexPath) as? T {
            return cell
        }
        // Debug 下直接断言暴露未注册/类型不匹配，避免静默返回不在重用池中的 cell
        assertionFailure("HMCoreKit: \(T.hm_className) dequeue 失败，请先调用 hm_registerCellClass/hm_registerCellNib 注册")
        return T()
    }
}
