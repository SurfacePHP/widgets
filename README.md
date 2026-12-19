# Widgets

Android home screen text widgets. Private development package, `composer require surfacephp/widgets:dev-main`
after registering this repository as a Composer VCS source. Rebuild the native app.

```php
use Surface\Widgets\Widgets;

Widgets::update('Today', 'Three tasks left');
Widgets::pin();
```

update persists one title and body shared by all instances and returns the number updated. pin requests launcher confirmation; true means the request was submitted. Tap the widget to launch the app. Do not show sensitive data on a shared home screen.

Run `composer test` for the PHP bridge contract. Native behavior requires a device.
 Regenerate the manifest AAR with `python3 bin/manifest` after editing XML.

## iOS

Set `SURFACE_WIDGETS_GROUP` to the shared App Group (e.g. group.dev.example.app).
Both targets need that group entitlement. update returns true after requesting a timeline reload.
Add the widget manually from the Home Screen; pin is Android only. See ios/README.md.


## Desktop support

Windows 10 packaged apps: update submits a medium Live Tile. Pin the app manually. Windows 11 removed Live Tiles, so this is not a Windows 11 Widgets board provider.


## macOS desktop

Build `bash native/macos/build.sh /absolute/path/libsurface_plugin_widgets.dylib` for macOS 13+. Build ios/Bridge.swift and Shared.swift in a macOS SurfaceWidgets framework. Build Extension.swift and Shared.swift as a macOS 14+ WidgetKit extension. Set SurfaceWidgetGroup in the extension and SURFACE_WIDGETS_GROUP when packaging the host. Sign both with matching App Group entitlements. Add the widget manually.
