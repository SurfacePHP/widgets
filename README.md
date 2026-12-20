<p align="center">
  <a href="https://github.com/SurfacePHP/surface"><img src="docs/banner.svg" alt="SurfacePHP Widgets" width="100%"></a>
</p>

<p align="center"><strong>Home screen text widgets for Android and iOS</strong></p>

<p align="center">
  <a href="https://packagist.org/packages/surfacephp/widgets"><img alt="Packagist downloads" src="https://img.shields.io/packagist/dt/surfacephp/widgets?style=flat-square&amp;logo=packagist"></a>
</p>

<p align="center"><a href="LICENSE">MIT</a> · <a href="https://opencollective.com/surfacephp">Sponsor SurfacePHP</a></p>

Android home screen text widgets.

Install with `composer require surfacephp/widgets`. Rebuild the native app.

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
