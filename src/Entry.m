#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

static NSString *launchMode(NSArray *args, CGEventFlags flags) {
    if([args containsObject:@"--check"])return @"--check";
    if((flags & kCGEventFlagMaskAlternate)||[args containsObject:@"--settings"])return @"--settings";
    return @"--quick";
}

#ifndef KITTYSKIN_TEST
#import <AppKit/AppKit.h>
#import "Launcher.m"

@interface SkinDelegate : NSObject <NSApplicationDelegate>
@property(copy) NSString *mode;
@property BOOL ready, busy, finished;
@end

@implementation SkinDelegate
-(void)applicationDidFinishLaunching:(NSNotification *)note{
    // Keep the responsible app alive for macOS privacy prompts.
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED,0),^{
        @autoreleasepool {
            runSession(self.mode,NSBundle.mainBundle.resourcePath,^{
                dispatch_async(dispatch_get_main_queue(),^{self.ready=YES;});
            });
        }
        dispatch_async(dispatch_get_main_queue(),^{
            self.finished=YES;
            if(!self.busy)[NSApp terminate:nil];
        });
    });
}

-(BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)visible{
    if(!self.ready||self.finished||self.busy)return NO;
    BOOL settings=(CGEventSourceFlagsState(kCGEventSourceStateCombinedSessionState)&kCGEventFlagMaskAlternate)!=0;
    self.busy=YES;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED,0),^{
        @autoreleasepool {
            if(settings)selection(NSBundle.mainBundle.resourcePath,YES);
            else if(running()==0 && verified())run(@"/usr/bin/open",@[app]);
        }
        dispatch_async(dispatch_get_main_queue(),^{
            self.busy=NO;
            if(self.finished)[NSApp terminate:nil];
        });
    });
    return NO;
}
@end

int main(void){@autoreleasepool{
    CGEventFlags flags=CGEventSourceFlagsState(kCGEventSourceStateCombinedSessionState);
    NSString *mode=launchMode(NSProcessInfo.processInfo.arguments,flags);
    if([mode isEqual:@"--check"])return runSession(mode,NSBundle.mainBundle.resourcePath,nil);
    [NSApplication sharedApplication];
    __attribute__((objc_precise_lifetime)) SkinDelegate *delegate=[SkinDelegate new];
    delegate.mode=mode;
    NSApp.delegate=delegate;
    [NSApp run];
    return 0;
}}
#endif
