import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public struct FrostedIconResource: Hashable {
    public let rawValue: String
    public let bundle: Bundle

    public init(_ name: String, bundle: Bundle) {
        rawValue = name
        self.bundle = bundle
    }
}

public extension Image {
    init(_ icon: FrostedIconResource) {
        self.init(icon.rawValue, bundle: icon.bundle)
    }
}

#if canImport(UIKit)
public extension UIImage {
    convenience init?(_ icon: FrostedIconResource) {
        self.init(named: icon.rawValue, in: icon.bundle, compatibleWith: nil)
    }
}
#elseif canImport(AppKit)
public extension NSImage {
    convenience init?(_ icon: FrostedIconResource) {
        guard let image = icon.bundle.image(forResource: icon.rawValue) else { return nil }
        self.init(size: image.size)
        addRepresentations(image.representations)
        isTemplate = image.isTemplate
    }
}
#endif
