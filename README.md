# frosted-ui-swift

## Binary distribution

Publishing a stable GitHub release (for example, `0.9.0`) runs `Release XCFramework`.
It archives iOS, iOS Simulator, macOS and Mac Catalyst with Xcode 26.5, checks imports
for every architecture, attaches `FrostedUI.xcframework.zip` and `FrostedUICore.xcframework.zip` to that release, and
creates the matching `binary/0.9.0` tag. The source release must be a commit on `main`.

The binary tag keeps the source tree and replaces only `Package.swift` with a
checksum-pinned binary targets. Consumers opt in without changing their imports:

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

`FrostedUICore` is a separate library product and module in this repository. It
contains `FrostedIconSet` and bundle-aware `FrostedIconResource` values, with no
assets or dependency on the catalog. Both Frosted UI and Frosted Icons import and
re-export Core. An icons-only consumer links Core without the UI components;
a UI-only consumer never depends on the icons repository.

Add the `FrostedIcons` product and `import FrostedIcons` to use catalog APIs.
The icons package generates the family definitions; buttons select the matching
12, 16, 20, or 24-point artwork automatically:

```swift
import SwiftUI
import FrostedUI
import FrostedIcons

Button("Continue") {}
    .buttonStyle(.frosted(size: .three, color: .gray, leading: .plus))

FrostedIconButton(size: .two, color: .gray, icon: .plus) {}
Image(FrostedIconSet.plus.size24)
```

UI-only consumers can pass ordinary images:

```swift
import SwiftUI
import FrostedUI

FrostedIconButton(size: .three, color: .gray, icon: Image(systemName: "plus")) {}
Button("Continue") {}
    .buttonStyle(.frosted(size: .three, color: .gray, leading: Image(systemName: "plus")))
```

This remains a breaking source and binary change: rebuild clients when upgrading.
`FrostedIconSet.size12` through `size32` now return `FrostedIconResource` rather
than the catalog-specific `FrostedIcon` enum. `Image`, `UIImage`, and `NSImage`
initializers accept those references. Code explicitly requiring the enum should
use the corresponding individual case, such as `FrostedIcon.plus24`.
`AIBallView` remains in Frosted UI.

Publish the UI/Core source and binary release before releasing the dependent icons
update. Both binaries must resolve the same Core module from this repository.

Icon and pictogram generation workflows moved to the icons repository. Frosted
UI retains only the ten small icon variants its credit-card component uses,
alongside its existing component artwork and colors.

Consumers with custom asset-trimming scripts must update them for the separate
`FrostedIcons` module, bundle, and catalog paths before upgrading. Existing scripts
that expect the full catalogs inside Frosted UI are no longer compatible.
