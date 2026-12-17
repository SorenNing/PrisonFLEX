#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "FLEXManager.h"

// The physical volume buttons are dispatched by SpringBoard, not by the target
// application. This loader is intentionally a SpringBoard-only hook.
static BOOL gVolumeUpHeld = NO;
static BOOL gVolumeDownHeld = NO;
static BOOL gShortcutFired = NO;
static NSTimeInterval gVolumeUpBegan = 0;
static NSTimeInterval gVolumeDownBegan = 0;

static BOOL PrisonFLEXIsUp(UIPress *press) {
    return press.type == UIPressTypeVolumeUp || press.type == (UIPressType)102;
}

static BOOL PrisonFLEXIsDown(UIPress *press) {
    return press.type == UIPressTypeVolumeDown || press.type == (UIPressType)103;
}

static void PrisonFLEXShow(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        FLEXManager *manager = FLEXManager.sharedManager;
        if (!manager.isHidden) return;
        UIWindowScene *scene = nil;
        if (@available(iOS 13.0, *)) {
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

static void PrisonFLEXResetIfReleased(void) {
    if (!gVolumeUpHeld || !gVolumeDownHeld) {
        gShortcutFired = NO;
        if (!gVolumeUpHeld) gVolumeUpBegan = 0;
        if (!gVolumeDownHeld) gVolumeDownBegan = 0;
    }
}

@interface SpringBoard : NSObject
- (BOOL)_handlePhysicalButtonEvent:(UIPressesEvent *)event;
@end

%hook SpringBoard

- (BOOL)_handlePhysicalButtonEvent:(UIPressesEvent *)event {
    BOOL sawUp = NO;
    BOOL sawDown = NO;
    NSTimeInterval now = CACurrentMediaTime();

    for (UIPress *press in event.allPresses) {
        BOOL isUp = PrisonFLEXIsUp(press);
        BOOL isDown = PrisonFLEXIsDown(press);
        if (!isUp && !isDown) continue;
        if (isUp) sawUp = YES;
        if (isDown) sawDown = YES;

        UIPressPhase phase = press.phase;
        if (phase == UIPressPhaseBegan || phase == UIPressPhaseChanged) {
            if (isUp) {
                if (!gVolumeUpHeld) gVolumeUpBegan = now;
                gVolumeUpHeld = YES;
            }
            if (isDown) {
                if (!gVolumeDownHeld) gVolumeDownBegan = now;
                gVolumeDownHeld = YES;
            }
        } else if (phase == UIPressPhaseEnded || phase == UIPressPhaseCancelled) {
            if (isUp) gVolumeUpHeld = NO;
            if (isDown) gVolumeDownHeld = NO;
        }
    }

    BOOL sameEvent = sawUp && sawDown;
    BOOL overlap = gVolumeUpHeld && gVolumeDownHeld;
    BOOL closeBegins = gVolumeUpBegan > 0 && gVolumeDownBegan > 0 &&
        fabs(gVolumeUpBegan - gVolumeDownBegan) <= 0.12;
    if ((sameEvent || (overlap && closeBegins)) && !gShortcutFired) {
        gShortcutFired = YES;
        PrisonFLEXShow();
    }
    PrisonFLEXResetIfReleased();
    return %orig;
}

%end
