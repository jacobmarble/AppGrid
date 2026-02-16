#import <Cocoa/Cocoa.h>
#import <ServiceManagement/ServiceManagement.h>

@interface SDOpenAtLogin : NSObject

+ (BOOL) opensAtLogin;
+ (void) setOpensAtLogin:(BOOL)opensAtLogin;

@end
