#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

static NSString *launchMode(NSArray *args, CGEventFlags flags) {
    if([args containsObject:@"--check"])return @"--check";
    if((flags & kCGEventFlagMaskAlternate)||[args containsObject:@"--settings"])return @"--settings";
    return @"--quick";
}

#ifndef KITTYSKIN_TEST
int main(void){@autoreleasepool{
    CGEventFlags flags=CGEventSourceFlagsState(kCGEventSourceStateCombinedSessionState);
    NSString *mode=launchMode(NSProcessInfo.processInfo.arguments,flags);
    NSTask *task=[NSTask new];
    task.executableURL=[NSBundle.mainBundle.bundleURL URLByAppendingPathComponent:@"Contents/Helpers/KittySkinSession"];
    task.arguments=@[mode];
    if(![task launchAndReturnError:nil]){
        fprintf(stderr,"Cannot start KittySkinSession\n");
        return 1;
    }
    // Return control to the Dock.
    if(![mode isEqual:@"--check"])return 0;
    [task waitUntilExit];
    return task.terminationStatus;
}}
#endif
