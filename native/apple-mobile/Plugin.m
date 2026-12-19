#import "SurfaceApplePlugin.h"

@protocol SurfaceWidgetsHandler <NSObject>
+ (void)performOperation:(NSString *)op arguments:(NSDictionary *)args completion:(SurfaceCompletion)done;
@end

SURFACE_APPLE_PLUGIN(widgets, ^(NSString *op, NSDictionary *args, SurfaceCompletion done) {
#if TARGET_OS_IOS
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
})
