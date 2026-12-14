@testable import FrostedUI
import SwiftUI
import XCTest

final class FrostedIconSizingTests: XCTestCase {
    func testButtonsSelectTheMatchingArtworkForEverySize() {
        let bundle = Bundle(for: Self.self)
        let icons = FrostedIconSet(
            size12: .init("icon12", bundle: bundle),
            size16: .init("icon16", bundle: bundle),
            size20: .init("icon20", bundle: bundle),
            size24: .init("icon24", bundle: bundle),
            size32: .init("icon32", bundle: bundle)
        )
        let cases: [(FrostedButtonStyle.Size, FrostedIconResource)] = [
            (.one, icons.size12), (.two, icons.size16),
            (.three, icons.size20), (.four, icons.size24),
        ]
        for (size, resource) in cases {
            let button = FrostedIconButton(size: size, color: .gray, icon: icons) {}
            let style: FrostedButtonStyle = .frosted(size: size, color: .gray, leading: icons, trailing: icons)
            let semantic: SemanticFrostedButtonStyle = .frosted(size: size, leading: icons, trailing: icons)
            XCTAssertEqual(button.icon[size.iconAssetSize], resource)
            XCTAssertEqual(style.leading?[size.iconAssetSize], resource)
            XCTAssertEqual(style.trailing?[size.iconAssetSize], resource)
            XCTAssertEqual(semantic.leading?[size.iconAssetSize], resource)
            XCTAssertEqual(semantic.trailing?[size.iconAssetSize], resource)
        }
    }

    func testAbsentIconsRemainSupported() {
        let empty: FrostedButtonStyle = .frosted(size: .three, color: .gray)
        let nilIcons: FrostedButtonStyle = .frosted(size: .three, color: .gray, leading: nil, trailing: nil)
        XCTAssertNil(empty.leading)
        XCTAssertNil(nilIcons.trailing)
    }
}
