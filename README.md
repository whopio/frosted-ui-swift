# frosted-ui-swift

## Binary distribution

Publishing a new stable GitHub release runs `Release XCFramework`.
It archives iOS, iOS Simulator, macOS and Mac Catalyst with Xcode 26.5, checks imports
for every architecture, attaches `FrostedUI.xcframework.zip` and `FrostedUICore.xcframework.zip` to that release, and
creates the matching `binary/<version>` tag. The source release must be a commit on `main`.

The binary tag keeps the source tree and replaces only `Package.swift` with
checksum-pinned binary targets. Consumers opt in without changing their imports:

```swift
.package(url: "https://github.com/whopio/frosted-ui-swift.git", revision: "binary/<version>")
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
artwork and brand pictograms. It does not contain the full icon catalog.

## Icons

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

Icon generation moved to the icons repository. Brand pictograms, `FrostedBrandAsset`,
and their generation workflow remain in Frosted UI, alongside its component artwork,
colors, and the ten small icon variants its credit-card component uses.

Consumers with custom asset-trimming scripts must update them for the separate
`FrostedIcons` module, bundle, and catalog paths before upgrading. Existing scripts
that expect the full catalogs inside Frosted UI are no longer compatible.

## Generate brand assets

Brand assets are the full-color illustrations exported from the Figma Brand Library (e.g. `BEAKER-GREEN.svg`, `5G-BLUE.svg`, etc.). They live in `Sources/FrostedUI/Resources/BrandAssets.xcassets` and are exposed through the `FrostedBrandAsset` enum in `Sources/FrostedUI/BrandAssets/BrandAsset+Extensions.swift`.

To regenerate them from a folder (or zip) of SVGs:

```bash
# From the repo root, point the script at the folder Figma exported.
./bin/generate_frosted_brand_assets.sh /path/to/Brand\ Library\ folder

# Or pass a zip file directly:
./bin/generate_frosted_brand_assets.sh /path/to/brand-library.zip
```

The script will:

1. Clear `Sources/FrostedUI/Resources/BrandAssets.xcassets` (preserving its `Contents.json`).
2. Group each set of SVGs by base name and ship them as one imageset per base. Only the regular SVG is shipped — `_dark.svg` siblings are currently skipped because they only tweak a few near-black shades (no perceivable difference at runtime) and would double the asset bundle. Dark-mode shipping is one commented line away in `generate_frosted_brand_assets.sh` (search for `DARK MODE DISABLED`) when those files diverge enough to matter.
3. Treat each `_over_orange.svg` as a separate asset, named after the color that replaces the orange in the variant (e.g. `bookBlue`, `droneGreen`). The script picks the dominant non-gray color family that the variant introduces, ignoring shade-only tweaks. Variants that don't actually recolor anything (Figma re-exports with the same palette) are dropped — the regular asset reads fine on orange already.
4. Convert each filename to lowerCamelCase (`BEAKER-GREEN.svg` → `beakerGreen`). Names that start with a digit are prefixed with `asset` (`3D-PRINTER-GREEN.svg` → `asset3DPrinterGreen`).
5. Compress every SVG with [`svgo`](https://github.com/svg/svgo) (auto-installed via `npm install -g svgo` if missing).
6. Regenerate `BrandAsset+Extensions.swift` with one `FrostedBrandAsset` case per imageset and `Image` / `UIImage` initializers.

Usage in code:

```swift
// Light + dark switch automatically based on the environment:
Image(FrostedBrandAsset.beakerGreen)
    .resizable()
    .scaledToFit()

// Reach for the orange-friendly variant explicitly when drawing on orange:
Image(FrostedBrandAsset.bookBlue)
    .resizable()
    .scaledToFit()
```

## Sync pictograms

Run the `Sync Frosted Pictograms` GitHub action to pull the committed light,
dark, and orange SVGs from
[`whopio/frosted-ui/packages/frosted-ui-icons/pictograms`](https://github.com/whopio/frosted-ui/tree/main/packages/frosted-ui-icons/pictograms).
The action opens a draft pull request containing the regenerated
`BrandAssets.xcassets` catalog and `FrostedBrandAsset` Swift API. It uses the
existing brand-asset generator to omit near-duplicate dark variants, discard
orange variants that do not materially recolor the artwork, and compress the
remaining SVGs with a pinned SVGO version.

To generate the same output locally:

```bash
./bin/generate_frosted_brand_assets.sh /path/to/frosted-ui/packages/frosted-ui-icons/pictograms
```
