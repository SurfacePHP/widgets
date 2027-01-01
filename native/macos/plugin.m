#import <AppKit/AppKit.h>
#define PLUGIN_ID "widgets"
#include "abi.h"
#include "requests.h"
typedef void (^SurfaceCompletion)(id, NSString *);
#define SurfacePendingOperation SurfaceWidgetUpdate
#include "../apple-operation.h"
#include "../apple-widgets.h"

__attribute__((visibility("default"))) void surface_plugin_shutdown(void) {
    if (NSThread.isMainThread) [SurfaceWidgetUpdate stopAll:nil];
    else dispatch_async(dispatch_get_main_queue(), ^{ [SurfaceWidgetUpdate stopAll:nil]; });
}

static NSDictionary *dispatch(NSString *op, NSDictionary *args) {
    return submit(op, args, ^(NSString *token) {
        updateWidget(op, args, ^(id value, NSString *reason) {
            finish_request(token, reason ? failure(reason) : success(value));
        });
    });
}
