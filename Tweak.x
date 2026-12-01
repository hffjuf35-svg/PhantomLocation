#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <objc/runtime.h>
#import <stdlib.h>
#import <string.h>
static IMP original;
static void encodeLocation(CLLocation *self, SEL cmd, NSCoder *coder) {
    CLLocation *value = self;
    @try {
        NSDictionary *p = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.example.phantomlocation.plist"];
        if ([p[@"Enabled"] boolValue] && p[@"Latitude"] && p[@"Longitude"]) {
            CLLocationCoordinate2D c = CLLocationCoordinate2DMake([p[@"Latitude"] doubleValue], [p[@"Longitude"] doubleValue]);
            if (CLLocationCoordinate2DIsValid(c) && CLLocationCoordinate2DIsValid(self.coordinate)) {
                value = [[CLLocation alloc] initWithCoordinate:c altitude:0 horizontalAccuracy:10 verticalAccuracy:15 timestamp:self.timestamp] ?: self;
            }
        }
    } @catch (NSException *e) { value = self; }
    ((void (*)(id, SEL, NSCoder *))original)(value, cmd, coder);
}
%ctor {
    @autoreleasepool {
        const char *name = getprogname();
        if (!name || strcmp(name, "locationd")) return;
        Method m = class_getInstanceMethod(CLLocation.class, @selector(encodeWithCoder:));
        if (m) {
            original = method_getImplementation(m);
            method_setImplementation(m, (IMP)encodeLocation);
        }
    }
}
