# Packaging on macOS

Use Xcode 16+, XcodeGen, iOS 17+ and a separate build directory. Copy this
directory there. Export APP_ID matching the host, and for Widgets export
SURFACE_WIDGETS_GROUP matching both provisioning profiles.

```sh
xcodegen generate
xcodebuild -project SurfaceWidgets.xcodeproj -alltargets -configuration Release \
  -sdk iphonesimulator APP_ID="$APP_ID" SURFACE_WIDGETS_GROUP="${SURFACE_WIDGETS_GROUP:-}" \
  CODE_SIGNING_ALLOWED=NO SYMROOT="$PWD/build" build
```

Copy `build/Release-iphonesimulator/SurfaceWidgets.framework` to the Surface app's
`Frameworks/` and `SurfaceWidgetsExtension.appex` to `PlugIns/`. Sign the framework,
extension and app in that order. For devices use iphoneos, match the host
version and build settings, embed the extension's own provisioning profile
and sign with corresponding entitlements. Keep the host entitlements when
re-signing. Verify `codesign --verify --deep --strict My.app` before installing.
