//
//  UITableViewExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class HMTestTableCell: UITableViewCell {}
final class HMTestTableHeaderFooter: UITableViewHeaderFooterView {}

private final class HMTableDataSource: NSObject, UITableViewDataSource {
    var rowsPerSection: [Int] = [1, 1, 1]

    func numberOfSections(in tableView: UITableView) -> Int { rowsPerSection.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rowsPerSection[section]
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        tableView.dequeueReusableCell(withIdentifier: HM.className(HMTestTableCell.self), for: indexPath)
    }
}

final class UITableViewExtensionTest: XCTestCase {

    private var dataSource: HMTableDataSource!

    private func makeTableView(rowsPerSection: [Int] = [1, 1, 1], withDataSource: Bool = true) -> UITableView {
        let tableView = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        if withDataSource {
            dataSource = HMTableDataSource()
            dataSource.rowsPerSection = rowsPerSection
            tableView.dataSource = dataSource
            // reloadSections/reloadRows 会同步触发 cellForRow，必须先注册 cell
            tableView.hm_registerCellClass(HMTestTableCell.self)
            tableView.reloadData()
        }
        return tableView
    }

    // MARK: - hm_isEmpty

    func testIsEmpty_withRows_isFalse() {
        XCTAssertFalse(makeTableView(rowsPerSection: [1]).hm_isEmpty)
    }

    func testIsEmpty_allSectionsEmpty_isTrue() {
        XCTAssertTrue(makeTableView(rowsPerSection: [0, 0]).hm_isEmpty)
    }

    func testIsEmptyWithoutDataSource_isTrue() {
        XCTAssertTrue(makeTableView(withDataSource: false).hm_isEmpty)
    }

    // MARK: - hm_isEmpty(section:)

    func testIsEmptySection_emptySection() {
        let tableView = makeTableView(rowsPerSection: [1, 0])
        XCTAssertFalse(tableView.hm_isEmpty(section: 0))
        XCTAssertTrue(tableView.hm_isEmpty(section: 1))
    }

    // MARK: - hm_lastSection

    func testLastSection_hasSections() {
        XCTAssertEqual(makeTableView(rowsPerSection: [1, 1, 1]).hm_lastSection, 2)
    }

    func testLastSection_singleSection() {
        XCTAssertEqual(makeTableView(rowsPerSection: [3]).hm_lastSection, 0)
    }

    func testLastSection_noDataSource_usesSystemDefaultSingleSection() {
        // UITableView 没有 dataSource 时 numberOfSections 默认为 1，因此 hm_lastSection 为 0
        XCTAssertEqual(makeTableView(withDataSource: false).hm_lastSection, 0)
    }

    func testLastSection_zeroSectionsFromDataSource_returnsNil() {
        XCTAssertNil(makeTableView(rowsPerSection: []).hm_lastSection)
    }

    // MARK: - hm_lastSectionWithRows

    func testLastSectionWithRows_skipsTrailingEmptySections() {
        XCTAssertEqual(makeTableView(rowsPerSection: [1, 2, 0, 0]).hm_lastSectionWithRows, 1)
    }

    func testLastSectionWithRows_allEmpty_returnsNil() {
        XCTAssertNil(makeTableView(rowsPerSection: [0, 0]).hm_lastSectionWithRows)
    }

    // MARK: - hm_firstSectionWithRows

    func testFirstSectionWithRows_skipsLeadingEmptySections() {
        XCTAssertEqual(makeTableView(rowsPerSection: [0, 0, 2, 1]).hm_firstSectionWithRows, 2)
    }

    func testFirstSectionWithRows_allEmpty_returnsNil() {
        XCTAssertNil(makeTableView(rowsPerSection: [0, 0]).hm_firstSectionWithRows)
    }

    // MARK: - hm_reload(section:with:) / hm_reload(sections:with:) / hm_reload(row:with:)

    func testReloadSection_validSection() {
        let tableView = makeTableView(rowsPerSection: [1, 1])
        tableView.hm_reload(section: 1, with: .none)
        XCTAssertEqual(tableView.numberOfSections, 2)
    }

    func testReloadSection_outOfRange_isIgnored() {
        let tableView = makeTableView(rowsPerSection: [1])
        tableView.hm_reload(section: 5, with: .none)
        XCTAssertEqual(tableView.numberOfSections, 1)
    }

    func testReloadSections_variadic() {
        let tableView = makeTableView(rowsPerSection: [1, 1, 1])
        tableView.hm_reload(sections: 0, 1, with: .fade)
        XCTAssertEqual(tableView.numberOfSections, 3)
    }

    func testReloadRow() {
        let tableView = makeTableView(rowsPerSection: [3])
        tableView.hm_reload(row: IndexPath(row: 1, section: 0), with: .none)
        XCTAssertEqual(tableView.numberOfRows(inSection: 0), 3)
    }

    // MARK: - Cell 注册与复用

    func testRegisterCellClass_dequeuesByClassName() {
        let tableView = makeTableView(rowsPerSection: [3])
        tableView.hm_registerCellClass(HMTestTableCell.self)
        tableView.reloadData()

        let cell = tableView.hm_dequeueReusableCell(cellClass: HMTestTableCell.self,
                                                    indexPath: IndexPath(row: 0, section: 0))

        XCTAssertTrue(cell is HMTestTableCell)
    }

    func testRegisterCellNib_doesNotCrash() {
        let tableView = makeTableView(withDataSource: false)
        tableView.hm_registerCellNib(HMTestTableCell.self)
    }

    // MARK: - 表头表尾注册

    func testRegisterHeaderFooterViewClass_dequeuesByClassName() {
        let tableView = makeTableView(withDataSource: false)
        tableView.hm_registerHeaderFooterViewClass(HMTestTableHeaderFooter.self)

        let view = tableView.dequeueReusableHeaderFooterView(
            withIdentifier: HM.className(HMTestTableHeaderFooter.self))

        XCTAssertTrue(view is HMTestTableHeaderFooter)
    }

    func testRegisterHeaderFooterViewNib_doesNotCrash() {
        let tableView = makeTableView(withDataSource: false)
        tableView.hm_registerHeaderFooterViewNib(HMTestTableHeaderFooter.self)
    }
}
