//
//  UICollectionViewExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

private final class HMTestCollectionCell: UICollectionViewCell {}
private final class HMTestCollectionHeader: UICollectionReusableView {}
private final class HMTestCollectionFooter: UICollectionReusableView {}

private final class HMCollectionDataSource: NSObject, UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int { 1 }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 3 }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: HM.className(HMTestCollectionCell.self),
                                          for: indexPath)
    }

    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        let type: UICollectionReusableView.Type = kind == UICollectionView.elementKindSectionHeader
            ? HMTestCollectionHeader.self
            : HMTestCollectionFooter.self
        return collectionView.dequeueReusableSupplementaryView(ofKind: kind,
                                                               withReuseIdentifier: HM.className(type),
                                                               for: indexPath)
    }
}

final class UICollectionViewExtensionTest: XCTestCase {

    private var dataSource: HMCollectionDataSource!

    private func makeCollectionView(withDataSource: Bool = true) -> UICollectionView {
        let collectionView = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480),
                                              collectionViewLayout: UICollectionViewFlowLayout())
        if withDataSource {
            dataSource = HMCollectionDataSource()
            collectionView.dataSource = dataSource
            collectionView.hm_registerCellClass(HMTestCollectionCell.self)
            collectionView.reloadData()
        }
        return collectionView
    }

    // MARK: - hm_registerCellClass(_:)

    func testRegisterCellClass_canDequeueByClassName() {
        let collectionView = makeCollectionView()

        let cell = collectionView.hm_dequeueReusableCell(cellClass: HMTestCollectionCell.self,
                                                        indexPath: IndexPath(item: 0, section: 0))

        XCTAssertTrue(cell is HMTestCollectionCell)
    }

    // MARK: - hm_registerCellNib(_:)

    func testRegisterCellNib_doesNotCrash() {
        let collectionView = makeCollectionView(withDataSource: false)
        collectionView.hm_registerCellNib(HMTestCollectionCell.self)
    }

    // MARK: - hm_registerHeaderCellClass(_:)

    func testRegisterHeaderCellClass_returnsHeaderView() {
        let collectionView = makeCollectionView()
        collectionView.hm_registerHeaderCellClass(HMTestCollectionHeader.self)

        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: HM.className(HMTestCollectionHeader.self),
            for: IndexPath(item: 0, section: 0))

        XCTAssertTrue(header is HMTestCollectionHeader)
    }

    // MARK: - hm_registerHeaderCellNib(_:)

    func testRegisterHeaderCellNib_doesNotCrash() {
        let collectionView = makeCollectionView(withDataSource: false)
        collectionView.hm_registerHeaderCellNib(HMTestCollectionHeader.self)
    }

    // MARK: - hm_registerFooterCellClass(_:)

    func testRegisterFooterCellClass_returnsFooterView() {
        let collectionView = makeCollectionView()
        collectionView.hm_registerFooterCellClass(HMTestCollectionFooter.self)

        let footer = collectionView.dequeueReusableSupplementaryView(
            ofKind: UICollectionView.elementKindSectionFooter,
            withReuseIdentifier: HM.className(HMTestCollectionFooter.self),
            for: IndexPath(item: 0, section: 0))

        XCTAssertTrue(footer is HMTestCollectionFooter)
    }

    // MARK: - hm_registerFooterCellNib(_:)

    func testRegisterFooterCellNib_doesNotCrash() {
        let collectionView = makeCollectionView(withDataSource: false)
        collectionView.hm_registerFooterCellNib(HMTestCollectionFooter.self)
    }

    // MARK: - hm_dequeueReusableCell(cellClass:indexPath:)

    func testDequeueReusableCell_withoutRegistration_returnsFallbackInstance() {
        let collectionView = makeCollectionView(withDataSource: false)

        // 未注册时 dequeue 返回 nil，实现会回退到 T()
        let cell = collectionView.hm_dequeueReusableCell(cellClass: HMTestCollectionCell.self,
                                                        indexPath: IndexPath(item: 0, section: 0))

        XCTAssertTrue(cell is HMTestCollectionCell)
    }

    func testDequeueReusableCell_registered_returnsReusedCell() {
        let collectionView = makeCollectionView()

        let first = collectionView.hm_dequeueReusableCell(cellClass: HMTestCollectionCell.self,
                                                          indexPath: IndexPath(item: 0, section: 0))
        let second = collectionView.hm_dequeueReusableCell(cellClass: HMTestCollectionCell.self,
                                                           indexPath: IndexPath(item: 1, section: 0))

        XCTAssertTrue(first is HMTestCollectionCell)
        XCTAssertTrue(second is HMTestCollectionCell)
    }
}
