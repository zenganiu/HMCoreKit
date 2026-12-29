//
//  UIViewTransformTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIViewTransformTest: XCTestCase {

    // MARK: - hm_rotationX

    func testRotationX_changesLayerTransform() {
        let view = UIView()
        view.hm_rotationX(30)
        XCTAssertFalse(CATransform3DEqualToTransform(view.layer.transform, CATransform3DIdentity))
    }

    func testRotationX_setsRotationComponent() {
        let view = UIView()
        view.hm_rotationX(90)
        XCTAssertEqual(view.layer.transform.m22, 0, accuracy: 0.0001)
    }

    // MARK: - hm_rotationY

    func testRotationY_changesLayerTransform() {
        let view = UIView()
        view.hm_rotationY(45)
        XCTAssertFalse(CATransform3DEqualToTransform(view.layer.transform, CATransform3DIdentity))
    }

    func testRotationY_usesPerspective() {
        let view = UIView()
        view.hm_rotationY(90)
        XCTAssertEqual(view.layer.transform.m34, -0.001, accuracy: 0.000001)
    }

    // MARK: - hm_rotationZ

    func testRotationZ_rotatesWithinPlane() {
        let view = UIView()
        view.hm_rotationZ(90)
        // z 轴旋转 90°，m11 由 1 变为 0
        XCTAssertEqual(view.layer.transform.m11, 0, accuracy: 0.0001)
        XCTAssertEqual(view.layer.transform.m12, 1, accuracy: 0.0001)
    }

    // MARK: - hm_rotation(x:y:z:)

    func testRotation_allAxes_changesTransform() {
        let view = UIView()
        view.hm_rotation(x: 10, y: 20, z: 30)
        XCTAssertFalse(CATransform3DEqualToTransform(view.layer.transform, CATransform3DIdentity))
        XCTAssertEqual(view.layer.transform.m34, -0.001, accuracy: 0.000001)
    }

    func testRotation_allZero_keepsIdentityRotationWithPerspective() {
        let view = UIView()
        view.hm_rotation(x: 0, y: 0, z: 0)
        // m34 透视被写入，但旋转部分仍是单位矩阵
        XCTAssertEqual(view.layer.transform.m11, 1, accuracy: 0.0001)
        XCTAssertEqual(view.layer.transform.m12, 0, accuracy: 0.0001)
        XCTAssertEqual(view.layer.transform.m34, -0.001, accuracy: 0.000001)
    }

    // MARK: - hm_scale(x:y:)

    func testScale_setsScaleFactors() {
        let view = UIView()
        view.hm_scale(x: 2, y: 3)
        XCTAssertEqual(view.layer.transform.m11, 2, accuracy: 0.0001)
        XCTAssertEqual(view.layer.transform.m22, 3, accuracy: 0.0001)
    }

    func testScale_uniformIdentityValues() {
        let view = UIView()
        view.hm_scale(x: 1, y: 1)
        XCTAssertEqual(view.layer.transform.m11, 1, accuracy: 0.0001)
        XCTAssertEqual(view.layer.transform.m22, 1, accuracy: 0.0001)
        XCTAssertEqual(view.layer.transform.m33, 1, accuracy: 0.0001)
    }
}
