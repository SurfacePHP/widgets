@protocol SurfaceWidgetsHandler <NSObject>
+ (void)performOperation:(NSString *)op arguments:(NSDictionary *)args completion:(SurfaceCompletion)done;
@end

static void updateWidget(NSString *op, NSDictionary *args, SurfaceCompletion done) {
#if TARGET_OS_IOS || TARGET_OS_OSX
    if ([op isEqual:@"pin"]) { done(nil, @"widget_unavailable"); return; }
    if (![op isEqual:@"update"]) { done(nil, @"unknown_operation"); return; }
    NSString *body = args[@"body"];
    if (!surfaceText(args[@"title"], 120) || ![body isKindOfClass:NSString.class] ||
        [body lengthOfBytesUsingEncoding:NSUTF8StringEncoding] > 1024) {
        done(nil, @"invalid_request"); return;
    }
    SurfaceWidgetUpdate *request = [SurfaceWidgetUpdate begin:^(id value, NSString *error) {
        if (!error && (!surfaceBoolean(value) || ![value boolValue])) error = @"widget_unavailable";
        done(error ? nil : value, error);
    } seconds:30 timeout:@"widget_timeout"];
    @try {
        NSURL *url = [NSBundle.mainBundle.privateFrameworksURL URLByAppendingPathComponent:@"SurfaceWidgets.framework"];
        NSBundle *bundle = url ? [NSBundle bundleWithURL:url] : nil;
        if (![bundle load]) { [request resolve:nil error:@"missing_framework"]; return; }
        Class<SurfaceWidgetsHandler> handler = (Class<SurfaceWidgetsHandler>)[bundle classNamed:@"SurfaceWidgetsHandler"];
        if (![handler respondsToSelector:@selector(performOperation:arguments:completion:)]) {
            [request resolve:nil error:@"invalid_framework"]; return;
        }
        [handler performOperation:op arguments:args completion:request.callback];
    } @catch (NSException *exception) {
        [request resolve:nil error:@"widget_unavailable"];
    }
#else
    done(nil, @"unsupported_platform");
#endif
}
