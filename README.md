# frosted-ui-swift

## Binary distribution

Publishing a stable GitHub release (for example, `0.9.0`) runs `Release XCFramework`.
It archives iOS, iOS Simulator, macOS and Mac Catalyst with Xcode 26.5, checks imports
for every architecture, attaches `FrostedUI.xcframework.zip` to that release, and
creates the matching `binary/0.9.0` tag. The source release must be a commit on `main`.

The binary tag keeps the source tree and replaces only `Package.swift` with a
checksum-pinned binary target. Consumers opt in without changing their imports:

```swift
.package(url: "https://github.com/whopio/frosted-ui-swift.git", revision: "binary/0.9.0")
```

Use a binary tag only after its release workflow succeeds. Ordinary version tags
continue to build from source. Develop and run snapshot tests on a source tag or
`main`; do not edit generated binary tags. To recover an interrupted publication,
dispatch the workflow with the same source release tag. It reuses an already
uploaded archive after verifying its source revision and refuses to replace an
existing binary tag with different contents.

GitHub-hosted CI archives the libraries without a signing certificate; consuming
apps sign the embedded framework with their own identity. Local distribution
builds can sign with an installed Apple identity:

```sh
FROSTED_SIGNING_IDENTITY="<Apple signing identity>" bash bin/build_xcframework.sh
bash bin/verify_xcframework.sh .build/xcframework/FrostedUI.xcframework
```

The framework carries its compiled `Assets.car` with colors and component-specific
artwork. It does not contain the full icon or pictogram catalogs.

## Icons and pictograms

The icon catalog now lives in [frosted-icons-swift](https://github.com/whopio/frosted-icons-swift).
Frosted UI has no dependency on it. SDKs can use Frosted UI without shipping the
icon catalog; apps can explicitly add both packages.

This is a breaking source and binary change. `FrostedIcon`, `FrostedIconSet`, and
`FrostedBrandAsset` now require the `FrostedIcons` product and `import FrostedIcons`.
Rebuild clients when upgrading. `AIBallView` remains in Frosted UI.

Button styles' `leading` / `trailing` parameters and `FrostedIconButton`'s `icon`
parameter now accept SwiftUI `Image` values. They work with SF Symbols, your own
assets, or an image loaded by Frosted Icons:

```swift
import SwiftUI
import FrostedUI

Button("Continue") {}
    .buttonStyle(.frosted(size: .three, color: .gray, leading: Image(systemName: "plus")))

// With the optional FrostedIcons product added to your target:
import FrostedIcons

Button("Continue") {}
    .buttonStyle(.frosted(size: .three, color: .gray, leading: Image(FrostedIcon.plus20)))
```

Replace `leading: .plus` with `leading: Image(FrostedIcon.plus20)` for a size-three
button. Choose the artwork size to match the button: one → 12, two → 16,
three → 20, four → 24. Buttons fit the supplied image to that size.

Icon and pictogram generation workflows moved to the icons repository. Frosted
UI retains only the ten small icon variants its credit-card component uses,
alongside its existing component artwork and colors.

Consumers with custom asset-trimming scripts must update them for the separate
`FrostedIcons` module, bundle, and catalog paths before upgrading. Existing scripts
that expect the full catalogs inside Frosted UI are no longer compatible.
