#import "SDPreferencesWindowController.h"
#import "SDAccessibility.h"
#import <ShortcutRecorder/ShortcutRecorder.h>
#import "SDOpenAtLogin.h"
#import "SDPreferences.h"

@interface SDPreferencesWindowController ()

@property (nonatomic, weak) IBOutlet SRRecorderControl *alignAllToGridShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *alignThisToGridShortcutView;

@property (nonatomic, weak) IBOutlet SRRecorderControl *moveNextScreenShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *movePrevScreenShortcutView;

@property (nonatomic, weak) IBOutlet SRRecorderControl *moveLeftShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *moveRightShortcutView;

@property (nonatomic, weak) IBOutlet SRRecorderControl *growRightShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *shrinkRightShortcutView;

@property (nonatomic, weak) IBOutlet SRRecorderControl *increaseGridWidthShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *decreaseGridWidthShortcutView;

@property (nonatomic, weak) IBOutlet SRRecorderControl *maximizeShortcutView;

@property (nonatomic, weak) IBOutlet SRRecorderControl *shrinkToUpperRowShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *shrinkToLowerRowShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *fillEntireColumnShortcutView;

@property (nonatomic, weak) IBOutlet SRRecorderControl *focusWindowLeftShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *focusWindowRightShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *focusWindowUpShortcutView;
@property (nonatomic, weak) IBOutlet SRRecorderControl *focusWindowDownShortcutView;

@property IBOutlet NSButton* checkForUpdatesButton;
@property IBOutlet NSButton* openAtLoginButton;
@property IBOutlet NSButton* toggleMarginsButton;
@property (weak) IBOutlet NSTextField *marginWidthLabel;
@property (strong) IBOutlet NSStepper *marginStepper;

@property (readonly) SDAccessibility* accessibility;

@end

@implementation SDPreferencesWindowController

@dynamic accessibility;

+ (instancetype) singleton {
    static id s;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        s = [[self alloc] init];
    });
    return s;
}

- (IBAction) openAccessibility:(id)sender {
    [SDAccessibility openPanel];
}

- (IBAction) toggleUseWindowMargins:(id)sender {
    BOOL enabled = [sender state] == NSControlStateValueOn;
    [SDPreferences setUsesWindowMargins: enabled];
}

- (IBAction) toggleOpenAtLogin:(id)sender {
    BOOL enabled = [sender state] == NSControlStateValueOn;
    [SDOpenAtLogin setOpensAtLogin: enabled];
}

- (BOOL) showAccessibilityWarningIfNeeded {
    if (!self.accessibility.isEnabled) {
        [NSApp activate];
        [self showWindow: nil];
    }
    
    return !self.accessibility.isEnabled;
}

- (IBAction)marginWidth:(NSStepper *)sender {
    _marginWidthLabel.integerValue = sender.integerValue;
    [SDPreferences setWindowMargins: sender.integerValue];
}

- (SDAccessibility*) accessibility {
    return [SDAccessibility singleton];
}

- (NSString*) maybeEnableAccessibilityString {
    if (self.accessibility.isEnabled)
        return @"Accessibility is enabled. You're all set!";
    else
        return @"Enable Accessibility for AppGrid.";
}

- (NSImage*) isAccessibilityEnabledImage {
    if (self.accessibility.isEnabled)
        return [NSImage imageWithSystemSymbolName:@"checkmark.circle.fill" accessibilityDescription:nil];
    else
        return [NSImage imageWithSystemSymbolName:@"exclamationmark.triangle.fill" accessibilityDescription:nil];
}

+ (NSSet*) keyPathsForValuesAffectingMaybeEnableAccessibilityString {
    return [NSSet setWithArray:@[@"accessibility.isEnabled"]];
}

+ (NSSet*) keyPathsForValuesAffectingIsAccessibilityEnabledImage {
    return [NSSet setWithArray:@[@"accessibility.isEnabled"]];
}

- (NSString*) windowNibName {
    return @"PreferencesWindow";
}

- (void)bindRecorder:(SRRecorderControl *)recorder toDefaultsKey:(NSString *)key controller:(NSUserDefaultsController *)controller {
    NSString *keyPath = [NSString stringWithFormat:@"values.%@", key];
    [recorder bind:NSValueBinding toObject:controller withKeyPath:keyPath options:nil];
}

- (void)windowDidLoad {
    [super windowDidLoad];
    
    NSUserDefaultsController *defaults = [NSUserDefaultsController sharedUserDefaultsController];

    [self bindRecorder:self.alignAllToGridShortcutView toDefaultsKey:MyAlignAllToGridShortcutKey controller:defaults];
    [self bindRecorder:self.alignThisToGridShortcutView toDefaultsKey:MyAlignThisToGridShortcutKey controller:defaults];

    [self bindRecorder:self.moveNextScreenShortcutView toDefaultsKey:MyMoveNextScreenShortcutKey controller:defaults];
    [self bindRecorder:self.movePrevScreenShortcutView toDefaultsKey:MyMovePrevScreenShortcutKey controller:defaults];

    [self bindRecorder:self.moveLeftShortcutView toDefaultsKey:MyMoveLeftShortcutKey controller:defaults];
    [self bindRecorder:self.moveRightShortcutView toDefaultsKey:MyMoveRightShortcutKey controller:defaults];

    [self bindRecorder:self.growRightShortcutView toDefaultsKey:MyGrowRightShortcutKey controller:defaults];
    [self bindRecorder:self.shrinkRightShortcutView toDefaultsKey:MyShrinkRightShortcutKey controller:defaults];

    [self bindRecorder:self.increaseGridWidthShortcutView toDefaultsKey:MyIncreaseGridWidthShortcutKey controller:defaults];
    [self bindRecorder:self.decreaseGridWidthShortcutView toDefaultsKey:MyDecreaseGridWidthShortcutKey controller:defaults];

    [self bindRecorder:self.maximizeShortcutView toDefaultsKey:MyMaximizeShortcutKey controller:defaults];

    [self bindRecorder:self.focusWindowLeftShortcutView toDefaultsKey:MyFocusWindowLeftShortcutKey controller:defaults];
    [self bindRecorder:self.focusWindowRightShortcutView toDefaultsKey:MyFocusWindowRightShortcutKey controller:defaults];
    [self bindRecorder:self.focusWindowUpShortcutView toDefaultsKey:MyFocusWindowUpShortcutKey controller:defaults];
    [self bindRecorder:self.focusWindowDownShortcutView toDefaultsKey:MyFocusWindowDownShortcutKey controller:defaults];

    [self bindRecorder:self.shrinkToLowerRowShortcutView toDefaultsKey:MyShrinkToLowerRowShortcutKey controller:defaults];
    [self bindRecorder:self.shrinkToUpperRowShortcutView toDefaultsKey:MyShrinkToUpperRowShortcutKey controller:defaults];
    [self bindRecorder:self.fillEntireColumnShortcutView toDefaultsKey:MyFillEntireColumnShortcutKey controller:defaults];
    
    [self.openAtLoginButton setState: [SDOpenAtLogin opensAtLogin] ? NSControlStateValueOn : NSControlStateValueOff];
    [self.toggleMarginsButton setState: [SDPreferences usesWindowMargins] ? NSControlStateValueOn : NSControlStateValueOff];
    
    self.marginWidthLabel.integerValue = [SDPreferences windowMargins];
    self.marginStepper.integerValue = [SDPreferences windowMargins];
}

- (void) showWindow:(id)sender {
    if (![[self window] isVisible])
        [[self window] center];
    
    [super showWindow: sender];
}

- (IBAction) resetToDefaults:(id)sender {
    NSAlert *alert = [[NSAlert alloc] init];
    alert.messageText = @"Really reset to the default keys?";
    alert.informativeText = @"This will discard your custom AppGrid hot keys.";
    [alert addButtonWithTitle:@"Do Nothing"];
    [alert addButtonWithTitle:@"Reset Keys"];
    [alert beginSheetModalForWindow:[sender window] completionHandler:^(NSModalResponse returnCode) {
        if (returnCode == NSAlertSecondButtonReturn) {
            NSURL *url = [[NSBundle mainBundle] URLForResource:@"defaults" withExtension:@"plist"];
            NSData *data = [NSData dataWithContentsOfURL:url];
            NSError *error = nil;
            NSDictionary *defaults = [NSPropertyListSerialization propertyListWithData:data options:NSPropertyListImmutable format:NULL error:&error];
            if (error) {
                NSLog(@"Failed to load defaults.plist: %@", error);
                return;
            }
            for (NSString* key in defaults) {
                [[NSUserDefaults standardUserDefaults] setObject:defaults[key] forKey:key];
            }
        }
    }];
}

@end
