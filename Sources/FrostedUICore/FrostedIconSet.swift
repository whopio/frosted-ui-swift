import SwiftUI

public struct FrostedIconSet {
    public enum Size: Int, CaseIterable {
        case size12 = 12
        case size16 = 16
        case size20 = 20
        case size24 = 24
        case size32 = 32
    }

    public let size12: FrostedIconResource
    public let size16: FrostedIconResource
    public let size20: FrostedIconResource
    public let size24: FrostedIconResource
    public let size32: FrostedIconResource

    public init(
        size12: FrostedIconResource,
        size16: FrostedIconResource,
        size20: FrostedIconResource,
        size24: FrostedIconResource,
        size32: FrostedIconResource
    ) {
        self.size12 = size12
        self.size16 = size16
        self.size20 = size20
        self.size24 = size24
        self.size32 = size32
    }

    public subscript(size: Size) -> FrostedIconResource {
        switch size {
        case .size12: size12
        case .size16: size16
        case .size20: size20
        case .size24: size24
        case .size32: size32
        }
    }
}
