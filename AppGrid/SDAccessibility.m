#import "SDAccessibility.h"

#import <ApplicationServices/ApplicationServices.h>

@implementation SDAccessibility {
    NSTimer *_pollTimer;
}

+ (void) setup {
    [[NSDistributedNotificationCenter defaultCenter] addObserver:[self singleton]
                                                        selector:@selector(accessibilityChanged:)
                                                            name:@"com.apple.accessibility.api"
                                                          object:nil];

    [self singleton]->_pollTimer = [NSTimer scheduledTimerWithTimeInterval:5.0
                                                                   target:[self singleton]
                                                                 selector:@selector(recache)
                                                                 userInfo:nil
                                                                  repeats:YES];

    [[self singleton] recache];
}

- (void) recache {
    BOOL enabled = [SDAccessibility isEnabled];
    if (self.isEnabled != enabled) {
        self.isEnabled = enabled;
    }
}

- (void) dealloc {
    [_pollTimer invalidate];
}

+ (BOOL) isEnabled {
    return AXIsProcessTrustedWithOptions(NULL);
}

+ (void) openPanel {
    AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)@{(__bridge id)kAXTrustedCheckOptionPrompt: @YES});
}

+ (instancetype) singleton {
    static id s;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        s = [[self alloc] init];
    });
    return s;
}

- (void) accessibilityChanged:(NSNotification*)note {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self recache];
    });
}

@end
