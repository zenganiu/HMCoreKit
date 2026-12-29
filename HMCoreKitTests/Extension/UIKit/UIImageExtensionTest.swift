//
//  UIImageExtensionTest.swift
//  HMCoreKitTests
//
//  Created by dmcb on 2026/12/29.
//

import XCTest
import UIKit
@testable import HMCoreKit

final class UIImageExtensionTest: XCTestCase {

    private func makeImage(width: CGFloat = 40, height: CGFloat = 20) -> UIImage {
        UIImage(color: .red, size: CGSize(width: width, height: height))
    }

    // MARK: - init(color:size:)

    func testInitWithColor_setsSize() {
        let image = makeImage(width: 30, height: 60)
        XCTAssertEqual(image.size, CGSize(width: 30, height: 60))
        XCTAssertNotNil(image.cgImage)
    }

    // MARK: - hm_bytesSize / hm_kilobytesSize

    func testBytesSize_isPositive() {
        XCTAssertGreaterThan(makeImage().hm_bytesSize, 0)
    }

    func testKilobytesSize_isBytesDividedByThousandAndTwentyFour() {
        let image = makeImage()
        XCTAssertEqual(image.hm_kilobytesSize, image.hm_bytesSize / 1024)
    }

    // MARK: - hm_original / hm_template

    func testOriginal_renderingMode() {
        XCTAssertEqual(makeImage().hm_original.renderingMode, .alwaysOriginal)
    }

    func testTemplate_renderingMode() {
        XCTAssertEqual(makeImage().hm_template.renderingMode, .alwaysTemplate)
    }

    // MARK: - hm_width / hm_height

    func testWidthAndHeight() {
        let image = makeImage(width: 12, height: 34)
        XCTAssertEqual(image.hm_width, 12)
        XCTAssertEqual(image.hm_height, 34)
    }

    // MARK: - hm_compressed(quality:) / hm_compressedData(quality:)

    func testCompressed_returnsImage() throws {
        let image = try XCTUnwrap(makeImage().hm_compressed(quality: 0.5))
        XCTAssertEqual(image.size, makeImage().size)
    }

    func testCompressedData_lowerQualityProducesNoLargerData() {
        let image = UIImage(color: .orange, size: CGSize(width: 200, height: 200))
        let high = image.hm_compressedData(quality: 1)?.count ?? 0
        let low = image.hm_compressedData(quality: 0.1)?.count ?? 0
        XCTAssertGreaterThan(high, 0)
        XCTAssertGreaterThan(low, 0)
        XCTAssertLessThanOrEqual(low, high)
    }

    // MARK: - hm_cropped(to:)

    func testCropped_smallerRect_returnsCroppedSize() {
        let image = makeImage(width: 40, height: 20)

        let cropped = image.hm_cropped(to: CGRect(x: 0, y: 0, width: 20, height: 10))

        XCTAssertEqual(cropped.size, CGSize(width: 20, height: 10))
    }

    func testCropped_rectLargerThanImage_returnsOriginal() {
        let image = makeImage(width: 40, height: 20)

        let cropped = image.hm_cropped(to: CGRect(x: 0, y: 0, width: 100, height: 100))

        XCTAssertEqual(cropped.size, image.size)
    }

    // MARK: - hm_scaled(toHeight:) / hm_scaled(toWidth:)

    func testScaledToHeight_keepsAspectRatio() throws {
        let image = makeImage(width: 40, height: 20)

        let scaled = try XCTUnwrap(image.hm_scaled(toHeight: 40))

        XCTAssertEqual(scaled.size.height, 40, accuracy: 0.001)
        XCTAssertEqual(scaled.size.width, 80, accuracy: 0.001)
    }

    func testScaledToWidth_keepsAspectRatio() throws {
        let image = makeImage(width: 40, height: 20)

        let scaled = try XCTUnwrap(image.hm_scaled(toWidth: 20))

        XCTAssertEqual(scaled.size.width, 20, accuracy: 0.001)
        XCTAssertEqual(scaled.size.height, 10, accuracy: 0.001)
    }

    // MARK: - hm_rotated(by:)

    func testRotatedByRadians_returnsImage() throws {
        let image = try XCTUnwrap(makeImage().hm_rotated(by: .pi / 4))
        XCTAssertGreaterThan(image.size.width, 0)
    }

    func testRotatedByMeasurement_returnsImage() throws {
        let image = try XCTUnwrap(makeImage().hm_rotated(by: Measurement(value: 90, unit: .degrees)))
        XCTAssertGreaterThan(image.size.width, 0)
    }

    // MARK: - hm_filled(withColor:)

    func testFilled_returnsImageWithSameSize() {
        let image = makeImage(width: 10, height: 10)
        let filled = image.hm_filled(withColor: .blue)
        XCTAssertEqual(filled.size, image.size)
        XCTAssertNotNil(filled.cgImage)
    }

    // MARK: - hm_tint(_:blendMode:)

    func testTint_returnsImageWithSameSize() {
        let image = makeImage(width: 10, height: 10)
        let tinted = image.hm_tint(.green)
        XCTAssertEqual(tinted.size, image.size)
        XCTAssertNotNil(tinted.cgImage)
    }

    func testTint_customBlendMode() {
        let image = makeImage(width: 10, height: 10)
        let tinted = image.hm_tint(.green, blendMode: .sourceIn)
        XCTAssertEqual(tinted.size, image.size)
    }

    // MARK: - hm_withRoundedCorners(radius:)

    func testWithRoundedCorners_defaultIsCircle() throws {
        let image = makeImage(width: 20, height: 20)
        let rounded = try XCTUnwrap(image.hm_withRoundedCorners())
        XCTAssertEqual(rounded.size, image.size)
    }

    func testWithRoundedCorners_customRadius() throws {
        let image = makeImage(width: 40, height: 40)
        let rounded = try XCTUnwrap(image.hm_withRoundedCorners(radius: 5))
        XCTAssertEqual(rounded.size, image.size)
    }

    func testWithRoundedCorners_radiusTooLarge_fallsBackToCircle() throws {
        let image = makeImage(width: 40, height: 40)
        let rounded = try XCTUnwrap(image.hm_withRoundedCorners(radius: 100))
        XCTAssertEqual(rounded.size, image.size)
    }
}

final class StringImageExtensionTest: XCTestCase {

    // MARK: - String.hm_toImage()

    func testToImage_missingAsset_returnsNil() {
        XCTAssertNil("hm_not_exist_asset".hm_toImage())
    }
}
