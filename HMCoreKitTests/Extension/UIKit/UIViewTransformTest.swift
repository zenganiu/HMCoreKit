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

    func testRotationY_zeroAngle_keepsPerspective() {
        let view = UIView()
        view.hm_rotationY(0)
        XCTAssertEqual(view.layer.transform.m34, -0.001, accuracy: 0.000001)
    }

    func testRotationY_perspectiveIsScaledByCosine() {
        let view = UIView()
        view.hm_rotationY(90)
        // CATransform3DRotate 会把透视项一并旋转：m34' = m34 * cosθ，并非恒等于 -0.001
        let expected = -0.001 * cos(90.0 * Double.pi / 180)
        XCTAssertEqual(view.layer.transform.m34, expected, accuracy: 0.000001)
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
        // x/y 两次旋转都会作用于 m34：m34' = m34 * cos(x) * cos(y)，z 轴旋转不影响 m34
        let expected = -0.001 * cos(10.0 * Double.pi / 180) * cos(20.0 * Double.pi / 180)
        XCTAssertEqual(view.layer.transform.m34, expected, accuracy: 0.000001)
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
