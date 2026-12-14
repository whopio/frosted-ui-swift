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
            let expected = Image(resource)
            let button = FrostedIconButton(size: size, color: .gray, icon: icons) {}
            let style: FrostedButtonStyle = .frosted(size: size, color: .gray, leading: icons, trailing: icons)
            let semantic: SemanticFrostedButtonStyle = .frosted(size: size, leading: icons, trailing: icons)
            XCTAssertEqual(button.icon, expected)
            XCTAssertEqual(style.leading, expected)
            XCTAssertEqual(style.trailing, expected)
            XCTAssertEqual(semantic.leading, expected)
            XCTAssertEqual(semantic.trailing, expected)
        }
    }

    func testPlainImagesAndAbsentIconsRemainSupported() {
        let image = Image(systemName: "plus")
        let button = FrostedIconButton(size: .three, color: .gray, icon: image) {}
        let leading: FrostedButtonStyle = .frosted(size: .three, color: .gray, leading: image)
        let trailing: FrostedButtonStyle = .frosted(size: .three, color: .gray, trailing: image)
        let empty: FrostedButtonStyle = .frosted(size: .three, color: .gray)
        let nilIcons: FrostedButtonStyle = .frosted(size: .three, color: .gray, leading: nil, trailing: nil)
        XCTAssertEqual(button.icon, image)
        XCTAssertEqual(leading.leading, image)
        XCTAssertEqual(trailing.trailing, image)
        XCTAssertNil(empty.leading)
        XCTAssertNil(nilIcons.trailing)
    }
}
