#import "SurfaceApplePlugin.h"
#define SurfacePendingOperation SurfaceWidgetUpdate
#include "../apple-operation.h"
#include "../apple-widgets.h"

SURFACE_APPLE_PLUGIN(widgets, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
    updateWidget(op, args, done);
})
