#import "SDOpenAtLogin.h"

@implementation SDOpenAtLogin

+ (void) setOpensAtLogin:(BOOL)opensAtLogin {
    NSError *error = nil;
    if (opensAtLogin) {
        if (![SMAppService.mainAppService registerAndReturnError:&error]) {
            NSLog(@"Failed to register login item: %@", error);
        }
    }
    else {
        if (![SMAppService.mainAppService unregisterAndReturnError:&error]) {
            NSLog(@"Failed to unregister login item: %@", error);
        }
    }
}

+ (BOOL) opensAtLogin {
    return SMAppService.mainAppService.status == SMAppServiceStatusEnabled;
}

@end
