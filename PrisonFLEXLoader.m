#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "FLEXManager.h"

// iOS does not expose raw volume-button key-down events to UIKit. The supported
// observable signal is AVSystemController_SystemVolumeDidChangeNotification.
// We treat a rapid volume-up -> volume-down (or reverse) pair as the shortcut.
static NSTimeInterval gLastVolumeTime = 0;
static CGFloat gLastVolume = -1.0;
static BOOL gShortcutLatched = NO;

static UIWindow *PrisonFLEXActiveWindow(void) {
    UIWindow *key = nil;
    if (@available(iOS 13.0, *)) {
        for (UIScene *candidate in UIApplication.sharedApplication.connectedScenes) {
            if (candidate.activationState != UISceneActivationStateForegroundActive ||
                ![candidate isKindOfClass:UIWindowScene.class]) continue;
            for (UIWindow *window in ((UIWindowScene *)candidate).windows.reverseObjectEnumerator) {
                if (!window.hidden && window.alpha > 0.01 && window.windowLevel >= 0) return window;
            }
        }
    }
    return nil;
}

static void PrisonFLEXShow(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        FLEXManager *manager = FLEXManager.sharedManager;
        if (!manager.isHidden) return;
        UIWindow *window = PrisonFLEXActiveWindow();
        UIWindowScene *scene = window.windowScene;
        if (!scene && @available(iOS 13.0, *)) {
            for (UIScene *candidate in UIApplication.sharedApplication.connectedScenes) {
                if (candidate.activationState == UISceneActivationStateForegroundActive &&
                    [candidate isKindOfClass:UIWindowScene.class]) {
                    scene = (UIWindowScene *)candidate;
                    break;
                }
            }
        }
        if (scene) [manager showExplorerFromScene:scene];
        else [manager showExplorer];
    });
}

static void PrisonFLEXVolumeChanged(NSNotification *notification) {
    NSNumber *value = notification.userInfo[@"AVSystemController_AudioVolumeNotificationParameter"];
    if (!value) return;
    CGFloat volume = value.doubleValue;
    NSTimeInterval now = CACurrentMediaTime();
    if (gLastVolume < 0.0) {
        gLastVolume = volume;
        gLastVolumeTime = now;
        return;
    }

    CGFloat delta = volume - gLastVolume;
    BOOL directionChanged = (delta > 0.0001 && gLastVolume < volume) ||
                            (delta < -0.0001 && gLastVolume > volume);
    BOOL withinWindow = (now - gLastVolumeTime) <= 0.65;
    if (directionChanged && withinWindow && !gShortcutLatched) {
        gShortcutLatched = YES;
        PrisonFLEXShow();
    }
    // A quiet period arms the next pair. This avoids repeated volume notifications
    // opening FLEX multiple times while the buttons are held.
    if (!withinWindow || fabs(delta) > 0.2) gShortcutLatched = NO;
    gLastVolume = volume;
    gLastVolumeTime = now;
}

__attribute__((constructor)) static void PrisonFLEXInstallVolumeShortcut(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter]
            addObserverForName:@"AVSystemController_SystemVolumeDidChangeNotification"
            object:nil
            queue:[NSOperationQueue mainQueue]
            usingBlock:^(NSNotification *note) { PrisonFLEXVolumeChanged(note); }];
    });
}

// Keep a one-time +load entry point so the object file is retained by tweak
// loaders that do not run constructors until after UIKit has initialized.
@interface PrisonFLEXVolumeBootstrap : NSObject @end
@implementation PrisonFLEXVolumeBootstrap
+ (void)load { (void)self; }
@end
