import FrostedUICore
import Foundation
import XCTest

final class FrostedIconSetTests: XCTestCase {
    func testSizeSelectionPreservesTheAssetBundle() {
        let bundle = Bundle(for: Self.self)
        let otherBundle = Bundle.main
        let icons = FrostedIconSet(
            size12: .init("small", bundle: bundle),
            size16: .init("medium", bundle: bundle),
            size20: .init("large", bundle: otherBundle),
            size24: .init("larger", bundle: bundle),
            size32: .init("largest", bundle: bundle)
        )
        XCTAssertEqual(icons[.size12], icons.size12)
        XCTAssertEqual(icons[.size16], icons.size16)
        XCTAssertEqual(icons[.size20], icons.size20)
        XCTAssertEqual(icons[.size24], icons.size24)
        XCTAssertEqual(icons[.size32], icons.size32)
        XCTAssertEqual(icons[.size20].rawValue, "large")
        XCTAssertEqual(icons[.size20].bundle, otherBundle)
        XCTAssertEqual(icons[.size16].bundle, bundle)
        XCTAssertNotEqual(FrostedIconResource("same", bundle: bundle), FrostedIconResource("same", bundle: otherBundle))
    }
}
