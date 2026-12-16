//
//  Cocoa+FLEXShortcuts.m
//  Pods
//
//  Created by Tanner on 2/24/21.
//  
//

#import "Cocoa+FLEXShortcuts.h"
#import "FLEXZH.h"

@implementation UIAlertAction (FLEXShortcuts)
- (NSString *)flex_styleName {
    switch (self.style) {
        case UIAlertActionStyleDefault:
            return FLEXZ(@"Default style");
        case UIAlertActionStyleCancel:
            return FLEXZ(@"Cancel style");
        case UIAlertActionStyleDestructive:
            return FLEXZ(@"Destructive style");
            
        default:
            return [NSString stringWithFormat:FLEXZ(@"Unknown (%@)"), @(self.style)];
    }
}
@end
