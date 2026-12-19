#import <AppKit/AppKit.h>
#define PLUGIN_ID "widgets"
#include "abi.h"
#include "requests.h"
typedef void (^SurfaceCompletion)(id,NSString *);
static void invoke(NSString *,NSDictionary *,SurfaceCompletion);
static NSDictionary *dispatch(NSString *op, NSDictionary *args) {
    return submit(op, args, ^(NSString *token) {
        invoke(op,args,^(id value,NSString *reason) {
            finish_request(token, reason ? failure(reason) : success(value));
        });
    });
}

@protocol SurfaceWidgetsHandler <NSObject>
+ (void)performOperation:(NSString *)op arguments:(NSDictionary *)args completion:(SurfaceCompletion)done;
@end

static void invoke(NSString *op, NSDictionary *args, SurfaceCompletion done) {
#if TARGET_OS_OSX
    NSURL *url = [NSBundle.mainBundle.privateFrameworksURL URLByAppendingPathComponent:@"SurfaceWidgets.framework"];
    NSBundle *bundle = [NSBundle bundleWithURL:url];
    if (![bundle load]) { done(nil, @"missing_framework"); return; }
    Class<SurfaceWidgetsHandler> handler = (Class<SurfaceWidgetsHandler>)[bundle classNamed:@"SurfaceWidgetsHandler"];
    if (![handler respondsToSelector:@selector(performOperation:arguments:completion:)]) {
        done(nil, @"invalid_framework"); return;
    }
    [handler performOperation:op arguments:args completion:done];
#else
    done(nil, @"unsupported_platform");
#endif
}
