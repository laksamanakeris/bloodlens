// The About window of macOS, and its item in the app's menu. Blood makes that menu and has no way to add to it.
#import <AppKit/AppKit.h>

static NSString *about_text;

@interface BloodlensAbout : NSObject
@end
@implementation BloodlensAbout
- (void)show:(id)sender {
    (void)sender;
    NSWindow *window = NSApp.keyWindow ?: NSApp.orderedWindows.firstObject;
    if (!window || window.sheetParent || window.attachedSheet) return;
    NSAlert *alert = [[NSAlert alloc] init];
    alert.messageText = @"Bloodlens";
    alert.informativeText = about_text;
    // A sheet shows an icon only when it is set.
    alert.icon = NSApp.applicationIconImage;
    [alert addButtonWithTitle:@"Close"];
    // An alert ignores Escape unless it has a Cancel button.
    id escape = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskKeyDown handler:^NSEvent *(NSEvent *event) {
        if (event.keyCode != 53 || event.window != alert.window) return event;
        [window endSheet:alert.window];
        return nil;
    }];
    [alert beginSheetModalForWindow:window completionHandler:^(NSModalResponse response) {
        (void)response;
        [NSEvent removeMonitor:escape];
        // Without this, no window has the keyboard until the next click.
        [alert.window orderOut:nil];
        [window makeKeyWindow];
    }];
}
@end

static BloodlensAbout *about;

/// Call once, on the main thread, after the first window opened.
void bloodlens_about_init(const char *text, size_t len) {
    NSMenu *menu = NSApp.mainMenu.itemArray.firstObject.submenu;
    if (about || !menu) return;
    about_text = [[NSString alloc] initWithBytes:text length:len encoding:NSUTF8StringEncoding];
    about = [[BloodlensAbout alloc] init];
    [menu insertItemWithTitle:@"About Bloodlens" action:@selector(show:) keyEquivalent:@"" atIndex:0].target = about;
    [menu insertItem:[NSMenuItem separatorItem] atIndex:1];
}

void bloodlens_about_show(void) { [about show:nil]; }
