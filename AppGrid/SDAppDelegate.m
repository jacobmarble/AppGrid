#import "SDAppDelegate.h"
#import "SDWelcomeWindowController.h"
#import "SDPreferencesWindowController.h"
#import "SDAccessibility.h"
#import "SDGrid.h"

@interface SDAppDelegate ()

@property NSStatusItem* statusItem;
@property IBOutlet NSMenu* statusBarMenu;

@end

@implementation SDAppDelegate

- (void) loadStatusItem {
    NSImage* statusItemImage = [NSImage imageNamed:@"statusitem"];
    [statusItemImage setTemplate:YES];

    self.statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSSquareStatusItemLength];
    self.statusItem.button.image = statusItemImage;
    self.statusItem.menu = self.statusBarMenu;
}

- (void) awakeFromNib {
    [self loadStatusItem];
}

- (IBAction) reallyShowAboutPanel:(id)sender {
    [NSApp activate];
    [NSApp orderFrontStandardAboutPanel:sender];
}

- (IBAction) showHotKeysWindow:(id)sender {
    [NSApp activate];
    [[SDPreferencesWindowController singleton] showWindow: sender];
}

- (void) setupDefaults {
    NSURL *url = [[NSBundle mainBundle] URLForResource:@"defaults" withExtension:@"plist"];
    NSData *data = [NSData dataWithContentsOfURL:url];
    NSError *error = nil;
    NSDictionary *defaults = [NSPropertyListSerialization propertyListWithData:data options:NSPropertyListImmutable format:NULL error:&error];
    if (error) {
        NSLog(@"Failed to load defaults.plist: %@", error);
        return;
    }

    // Remove old MASShortcut values (NSData) so registered defaults (NSDictionary) take effect.
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    for (NSString *key in defaults) {
        if ([[ud objectForKey:key] isKindOfClass:[NSData class]]) {
            [ud removeObjectForKey:key];
        }
    }

    [ud registerDefaults:defaults];
}

- (void) applicationDidFinishLaunching:(NSNotification *)aNotification {
    [self setupDefaults];
    [SDAccessibility setup];
    [SDGrid setup];
    [[SDPreferencesWindowController singleton] showAccessibilityWarningIfNeeded];
    [SDWelcomeWindowController showInstructionsWindowFirstTimeOnly];
}

@end

int main(int argc, char *argv[]) {
    return NSApplicationMain(argc, (const char **)argv);
}
