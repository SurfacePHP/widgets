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
