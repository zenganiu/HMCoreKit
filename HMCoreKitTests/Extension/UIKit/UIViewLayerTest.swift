//
//  UIViewLayerTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/28.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIViewLayerTest: XCTestCase {

    // MARK: - hm_cornerRadius

    func testCornerRadius_defaultMasksToBoundsTrue() {
        let view = UIView()

        view.hm_cornerRadius(radius: 8)

        XCTAssertEqual(view.layer.cornerRadius, 8)
        XCTAssertTrue(view.layer.masksToBounds)
    }

    func testCornerRadius_masksToBoundsFalse_keepsLayerUnclipped() {
        let view = UIView()

        view.hm_cornerRadius(radius: 8, masksToBounds: false)

        XCTAssertEqual(view.layer.cornerRadius, 8)
        XCTAssertFalse(view.layer.masksToBounds)
    }

    // MARK: - hm_shadow

    func testShadow_appliesParametersAndDoesNotClip() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_cornerRadius(radius: 8, masksToBounds: false)
        view.hm_shadow(offset: CGSize(width: 1, height: 2), radius: 4, color: .black, opacity: 0.3)

        XCTAssertFalse(view.layer.masksToBounds)
        XCTAssertEqual(view.layer.shadowOffset, CGSize(width: 1, height: 2))
        XCTAssertEqual(view.layer.shadowRadius, 4)
        XCTAssertEqual(view.layer.shadowOpacity, 0.3, accuracy: 0.001)
        XCTAssertEqual(view.layer.shadowColor, UIColor.black.cgColor)
    }

    func testShadow_doesNotSetFixedShadowPath() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        // 旧实现会按调用时的 bounds 写死 shadowPath，布局变化后失效
        view.hm_shadow(offset: .zero, radius: 4, color: .black, opacity: 0.2, cornerRadius: 8)

        XCTAssertNil(view.layer.shadowPath)
    }

    // MARK: - hm_updateShadowPath

    func testUpdateShadowPath_setsPathMatchingCurrentBounds() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_updateShadowPath(cornerRadius: 8)

        let path = try? XCTUnwrap(view.layer.shadowPath)
        XCTAssertNotNil(path)
        XCTAssertEqual(path?.boundingBoxOfPath, view.bounds)
    }

    func testUpdateShadowPath_zeroBounds_clearsPath() {
        let view = UIView(frame: .zero)

        view.hm_updateShadowPath(cornerRadius: 8)

        XCTAssertNil(view.layer.shadowPath)
    }

    // MARK: - hm_border

    func testBorder_doesNotChangeMasksToBounds() {
        let view = UIView()
        view.layer.masksToBounds = false

        view.hm_border(width: 1, color: .red)

        XCTAssertEqual(view.layer.borderWidth, 1)
        XCTAssertEqual(view.layer.borderColor, UIColor.red.cgColor)
        XCTAssertFalse(view.layer.masksToBounds)
    }

    func testBorderTop_calledTwice_reusesSublayerInsteadOfStacking() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_borderTop(size: 1, color: .red)
        let countAfterFirst = view.layer.sublayers?.count ?? 0
        XCTAssertEqual(countAfterFirst, 1)

        view.hm_borderTop(size: 2, color: .blue)

        XCTAssertEqual(view.layer.sublayers?.count, countAfterFirst)
        let border = view.layer.sublayers?.first(where: { $0.name == "hm_borderTop" })
        XCTAssertNotNil(border)
        XCTAssertEqual(border?.frame, CGRect(x: 0, y: 0, width: 100, height: 2))
        XCTAssertEqual(border?.backgroundColor, UIColor.blue.cgColor)
    }

    func testBorderBottom_placesLineAtBottom() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_borderBottom(size: 1, color: .gray)

        let border = view.layer.sublayers?.first(where: { $0.name == "hm_borderBottom" })
        XCTAssertEqual(border?.frame, CGRect(x: 0, y: 49, width: 100, height: 1))
    }

    // MARK: - hm_drawCircle / hm_drawStroke

    func testDrawCircle_calledTwice_reusesShapeLayer() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))

        view.hm_drawCircle(fillColor: .red, strokeColor: .blue, strokeWidth: 2)
        let countAfterFirst = view.layer.sublayers?.count ?? 0
        view.hm_drawCircle(fillColor: .green, strokeColor: .yellow, strokeWidth: 4)

        XCTAssertEqual(view.layer.sublayers?.count, countAfterFirst)
        let shapeLayer = view.layer.sublayers?.compactMap({ $0 as? CAShapeLayer }).first(where: { $0.name == "hm_drawCircle" })
        XCTAssertNotNil(shapeLayer)
        XCTAssertEqual(shapeLayer?.lineWidth, 4)
        XCTAssertEqual(shapeLayer?.fillColor, UIColor.green.cgColor)
        XCTAssertEqual(shapeLayer?.strokeColor, UIColor.yellow.cgColor)
    }

    func testDrawStroke_calledTwice_reusesShapeLayer() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))

        view.hm_drawStroke(width: 1, color: .red)
        let countAfterFirst = view.layer.sublayers?.count ?? 0
        view.hm_drawStroke(width: 3, color: .blue)

        XCTAssertEqual(view.layer.sublayers?.count, countAfterFirst)
        let shapeLayer = view.layer.sublayers?.compactMap({ $0 as? CAShapeLayer }).first(where: { $0.name == "hm_drawStroke" })
        XCTAssertEqual(shapeLayer?.lineWidth, 3)
        XCTAssertEqual(shapeLayer?.strokeColor, UIColor.blue.cgColor)
    }

    // MARK: - hm_corners / hm_nakedView

    func testCorners_setsMaskedCornersAndDoesNotUseMaskLayer() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_corners([.topLeft, .bottomRight], radius: 10)

        XCTAssertEqual(view.layer.cornerRadius, 10)
        XCTAssertTrue(view.layer.masksToBounds)
        XCTAssertNil(view.layer.mask)
        let expected: CACornerMask = [.layerMinXMinYCorner, .layerMaxXMaxYCorner]
        XCTAssertEqual(view.layer.maskedCorners, expected)
    }

    func testCorners_allCorners() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_corners(.allCorners, radius: 12)

        XCTAssertEqual(view.layer.cornerRadius, 12)
        XCTAssertEqual(view.layer.maskedCorners, [.layerMinXMinYCorner, .layerMaxXMinYCorner,
                                                  .layerMinXMaxYCorner, .layerMaxXMaxYCorner])
    }

    func testNakedView_clearsBorderCornersAndMask() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
        view.layer.mask = CALayer()
        view.hm_corners([.topLeft], radius: 10)
        view.layer.mask = CALayer()
        view.hm_border(width: 2, color: .red)

        view.hm_nakedView()

        XCTAssertNil(view.layer.mask)
        XCTAssertEqual(view.layer.borderWidth, 0)
        XCTAssertEqual(view.layer.cornerRadius, 0)
        XCTAssertEqual(view.layer.maskedCorners, [])
    }

    // MARK: - hm_borderTopWithPadding

    func testBorderTopWithPadding_appliesPaddingOnBothSides() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_borderTopWithPadding(size: 2, color: .red, padding: 10)

        let border = view.layer.sublayers?.first(where: { $0.name == "hm_borderTopWithPadding" })
        XCTAssertEqual(border?.frame, CGRect(x: 10, y: 0, width: 80, height: 2))
        XCTAssertEqual(border?.backgroundColor, UIColor.red.cgColor)
    }

    // MARK: - hm_borderLeft / hm_borderRight

    func testBorderLeft_placesLineAtLeft() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_borderLeft(size: 3, color: .green)

        let border = view.layer.sublayers?.first(where: { $0.name == "hm_borderLeft" })
        XCTAssertEqual(border?.frame, CGRect(x: 0, y: 0, width: 3, height: 50))
        XCTAssertEqual(border?.backgroundColor, UIColor.green.cgColor)
    }

    func testBorderRight_placesLineAtRight() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_borderRight(size: 3, color: .blue)

        let border = view.layer.sublayers?.first(where: { $0.name == "hm_borderRight" })
        XCTAssertEqual(border?.frame, CGRect(x: 97, y: 0, width: 3, height: 50))
        XCTAssertEqual(border?.backgroundColor, UIColor.blue.cgColor)
    }

    func testBorderLeft_calledTwice_reusesSublayer() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))

        view.hm_borderLeft(size: 1, color: .red)
        view.hm_borderLeft(size: 2, color: .blue)

        XCTAssertEqual(view.layer.sublayers?.count, 1)
        XCTAssertEqual(view.layer.sublayers?.first?.frame, CGRect(x: 0, y: 0, width: 2, height: 50))
    }

    // MARK: - hm_roundView

    func testRoundView_withoutBorderColor_usesClearBorder() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 80))

        view.hm_roundView()

        XCTAssertEqual(view.layer.cornerRadius, 20)
        XCTAssertTrue(view.layer.masksToBounds)
        XCTAssertEqual(view.layer.borderWidth, 0)
        XCTAssertEqual(view.layer.borderColor, UIColor.clear.cgColor)
    }

    func testRoundView_withBorderColorAndWidth() {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 80))

        view.hm_roundView(withBorderColor: .red, withBorderWidth: 2)

        XCTAssertEqual(view.layer.cornerRadius, 20)
        XCTAssertEqual(view.layer.borderWidth, 2)
        XCTAssertEqual(view.layer.borderColor, UIColor.red.cgColor)
    }
}