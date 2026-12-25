#import <AppKit/AppKit.h>
#import "Theme.h"

static NSColor *rgb(NSString *s){
    unsigned v=0;[[NSScanner scannerWithString:[s substringFromIndex:1]] scanHexInt:&v];
    return [NSColor colorWithSRGBRed:(v>>16)/255. green:((v>>8)&255)/255. blue:(v&255)/255. alpha:1.];
}
static NSTextField *label(NSView *box,NSString *str,NSRect frame,CGFloat pts,BOOL bold){
    NSTextField *l=[NSTextField labelWithString:str]; l.frame=frame;
    l.font=[NSFont systemFontOfSize:pts weight:bold?NSFontWeightSemibold:NSFontWeightRegular];
    l.textColor=bold?NSColor.labelColor:NSColor.secondaryLabelColor;[box addSubview:l];return l;
}
@interface Sampler:NSView
@property(strong) NSDictionary *data;
@property(strong) NSArray *values;
@property(strong) NSImage *bunny,*kitty;
@property BOOL dark;
@end
@implementation Sampler
-(void)drawRect:(NSRect)rect{
    NSArray *v=_values;
    BOOL dark=self.dark;
    NSString *mode=dark?@"dark":@"light";
    NSDictionary *theme=_data[@"themes"][[v[Theme] intValue]][mode];
    NSBezierPath *paper=[NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:17 yRadius:17];
    [rgb(theme[@"page"]) setFill];[paper fill];[paper addClip];
    for(int i=0;i<3;i++)[_bunny drawInRect:NSMakeRect(i*198-65,-12,198,198) fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:[v[PatternAmount] doubleValue]*(dark?.0034:.01)];
    for(int i=0;i<2;i++){
        NSDictionary *c=_data[@"colors"][[v[i?Reply:Mine] intValue]][mode];
        NSRect b=i?NSMakeRect(18,12,234,40):NSMakeRect(228,62,196,40);
        CGFloat r=MIN(20,[v[Radius] floatValue]*.72);
        NSBezierPath *shape=[NSBezierPath bezierPathWithRoundedRect:b xRadius:r yRadius:r];
        [NSGraphicsContext saveGraphicsState];
        NSShadow *shadow=[NSShadow new];shadow.shadowOffset=NSMakeSize(0,-2);shadow.shadowColor=rgb(c[@"side"]);[shadow set];
        [[rgb(c[@"fill"]) colorWithAlphaComponent:[v[Opacity] floatValue]/100] setFill];[shape fill];[NSGraphicsContext restoreGraphicsState];
        CGFloat gloss=[v[Shine] floatValue]*(dark?.003:.008);
        NSGradient *glaze=[[NSGradient alloc] initWithColorsAndLocations:[NSColor colorWithWhite:1 alpha:gloss],0.0,[NSColor colorWithWhite:1 alpha:0],.38,[NSColor colorWithRed:.65 green:.8 blue:1 alpha:gloss*.35],1.0,nil];
        [glaze drawInBezierPath:shape angle:-90];
        CGFloat x=b.origin.x+15;
        if([v[Faces] boolValue]){
            NSRect badge=NSMakeRect(i?b.origin.x+8:NSMaxX(b)-35,b.origin.y+6,28,28);
            [NSGraphicsContext saveGraphicsState];NSBezierPath *oval=[NSBezierPath bezierPathWithOvalInRect:badge];[oval addClip];[NSColor.whiteColor setFill];[oval fill];
            if(i){[_bunny drawInRect:NSMakeRect(badge.origin.x-2,badge.origin.y-66,102,102)];x+=28;}
            else [_kitty drawInRect:NSInsetRect(badge,1,1)];
            [NSGraphicsContext restoreGraphicsState];
        }
        NSString *text=i?@"给你留了一颗小星星。":@"今天是什么颜色？";
        [text drawAtPoint:NSMakePoint(x,b.origin.y+11) withAttributes:@{NSFontAttributeName:[NSFont systemFontOfSize:14],NSForegroundColorAttributeName:rgb(c[@"ink"])}];
    }
}
@end
@interface Picker:NSObject
@property(strong) NSMutableArray *values,*controls,*labels;
@property(strong) NSDictionary *data;
@property(strong) Sampler *sample;
@property(strong) NSArray *profiles;
@property NSUInteger selected;
-(void)switchMode:(id)sender;
@property(strong) NSSegmentedControl *modes;
@property(strong) NSPanel *window;
@end
@implementation Picker
-(void)refresh{
    for(int i=0;i<OptionCount;i++){
        int n=[_values[i] intValue];NSControl *ctl=_controls[i];
        if(i<3)[(NSPopUpButton*)ctl selectItemAtIndex:n];
        else if(i<Faces){ctl.intValue=n;[_labels[i-Opacity] setStringValue:[NSString stringWithFormat:@"%d%@",n,i==Radius?@" px":@"%"]];}
        else [(NSButton*)ctl setState:n];
    }
    _sample.values=_values;[_sample setNeedsDisplay:YES];
}
-(void)edit:(NSControl*)sender{
    NSInteger i=sender.tag;
    if(i==Theme){
        _selected=[(NSPopUpButton*)sender indexOfSelectedItem];
        [self switchMode:nil];
        return;
    }
    _values[i]=@(i<3?[(NSPopUpButton*)sender indexOfSelectedItem]:sender.intValue);
    [self refresh];
}
-(void)switchMode:(id)sender{
    _sample.dark=_modes.selectedSegment==1;
    _values=_profiles[_selected][_sample.dark?@"dark":@"light"];
    [self refresh];
}
-(void)reset:(id)sender{
    [_values setArray:palettesForTheme(_data,_selected)[_sample.dark?@"dark":@"light"]];
    [self refresh];
}
-(void)done:(id)sender{[NSApp stopModalWithCode:NSModalResponseOK];}
-(void)cancel:(id)sender{[NSApp stopModalWithCode:NSModalResponseCancel];}
-(void)build:(NSString*)dir running:(BOOL)running {
    _controls=[NSMutableArray new];_labels=[NSMutableArray new];
    _window=[[NSPanel alloc]initWithContentRect:NSMakeRect(0,0,490,530) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    _window.title=@"🎀 KittySkin";_window.hidesOnDeactivate=NO;
    NSView *box=_window.contentView;
    label(box,@"外观设置",NSMakeRect(24,482,180,29),20,YES);
    _modes=[NSSegmentedControl segmentedControlWithLabels:@[@"浅色",@"深色"]
        trackingMode:NSSegmentSwitchTrackingSelectOne target:self action:@selector(switchMode:)];
    _modes.frame=NSMakeRect(328,481,140,32);
    _modes.selectedSegment=[[_window.effectiveAppearance bestMatchFromAppearancesWithNames:
        @[NSAppearanceNameAqua,NSAppearanceNameDarkAqua]] isEqual:NSAppearanceNameDarkAqua]?1:0;
    [box addSubview:_modes];
    _sample=[[Sampler alloc]initWithFrame:NSMakeRect(24,360,442,114)];
    _sample.data=_data;
    _sample.kitty=[[NSImage alloc]initWithContentsOfFile:[dir stringByAppendingPathComponent:@"hello-kitty.webp"]];
    _sample.bunny=[[NSImage alloc]initWithContentsOfFile:[dir stringByAppendingPathComponent:@"bunnies.webp"]];
    [box addSubview:_sample];
    NSArray *labels=@[@"主题",@"我的消息",@"助手回复",@"气泡不透明度",@"背景浓度",@"圆角",@"珍珠光泽",@"对话头像",@"进度气泡",@"长文易读",@"按压效果"];
    for(int i=0;i<OptionCount;i++){
        NSControl *ctl;
        if(i<3){
            CGFloat x=24+i*151;
            label(box,labels[i],NSMakeRect(x,329,136,19),12,NO);
            NSPopUpButton *pop=[[NSPopUpButton alloc]initWithFrame:NSMakeRect(x-3,294,145,32) pullsDown:NO];
            for(NSDictionary *row in _data[i==Theme?@"themes":@"colors"]){
                [pop addItemWithTitle:row[@"name"]];
                NSString *color=row[@"light"][i==Theme?@"trim":@"fill"];
                [pop lastItem].image=[NSImage imageWithSize:NSMakeSize(19,16) flipped:NO drawingHandler:^BOOL(NSRect rect){
                    [rgb(color) setFill];[[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(1,1,14,14)] fill];return YES;}];
            }
            ctl=pop;
        }else if(i<Faces){
            CGFloat y=255-(i-Opacity)*32;
            label(box,labels[i],NSMakeRect(24,y,110,20),13,YES);
            NSSlider *slider=[NSSlider sliderWithValue:0 minValue:[_data[@"min"][i] intValue] maxValue:[_data[@"max"][i] intValue] target:self action:@selector(edit:)];
            slider.frame=NSMakeRect(139,y-1,262,22);slider.continuous=YES;
            NSTextField *val=label(box,@"",NSMakeRect(404,y,60,20),13,NO);val.alignment=NSTextAlignmentRight;
            [_labels addObject:val];ctl=slider;
        }else{
            NSButton *b=[NSButton checkboxWithTitle:labels[i] target:self action:@selector(edit:)];
            b.frame=NSMakeRect(23+112*(i-Faces),116,109,22);ctl=b;
        }
        ctl.tag=i;ctl.target=self;ctl.action=@selector(edit:);[ctl setAccessibilityLabel:labels[i]];
        [box addSubview:ctl];[_controls addObject:ctl];
    }
    label(box,running?@"保存后按 ⌘Q 退出 ChatGPT，再打开 KittySkin。":@"切换深浅色会保留主题。每款主题单独记住你的设置。",NSMakeRect(24,76,452,22),12,NO);
    NSArray *titles=@[@"恢复默认",@"取消",running?@"保存设置":@"保存并启动"];
    for(int i=0;i<3;i++){
        NSButton *b=[NSButton buttonWithTitle:titles[i] target:self action:i==0?@selector(reset:):i==1?@selector(cancel:):@selector(done:)];
        b.frame=NSMakeRect(i==0?17:i==1?244:338,16,i==2?135:96,38);
        if(i)b.keyEquivalent=i==1?@"\033":@"\r";[box addSubview:b];
    }
    [self switchMode:nil];[_window center];
}
@end
int main(int argc,char **argv){@autoreleasepool{
    if(argc!=3)return 2;
    NSString *dir=[NSString stringWithUTF8String:argv[1]];
    [NSApplication sharedApplication];[NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];[NSApp finishLaunching];
    Picker *p=[Picker new];p.data=loadCatalog(dir);if(!p.data)return 2;
    NSUserDefaults *prefs=[[NSUserDefaults alloc]initWithSuiteName:@"io.github.yayayida.kittyskin"];
    NSDictionary *saved=[prefs dictionaryForKey:@"profiles-v4"];
    NSDictionary *legacy=[prefs dictionaryForKey:@"palettes-v3"];
    NSArray *v2=[prefs arrayForKey:@"palette-v2"];
    if(!legacy && validOptions(p.data,v2))legacy=@{@"light":v2};
    p.profiles=loadProfiles(p.data,saved,saved?nil:legacy);
    NSNumber *last=saved[@"selected"];
    p.selected=([last isKindOfClass:NSNumber.class]&&last.unsignedIntegerValue<p.profiles.count)
        ?last.unsignedIntegerValue:[p.data[@"defaults"][Theme] unsignedIntegerValue];
    [p build:dir running:!strcmp(argv[2],"open")];
#ifdef SNAPSHOT
    if(![p.window.title isEqual:@"🎀 KittySkin"])return 6;
    for(NSUInteger t=0;t<p.profiles.count;t++){
        NSPopUpButton *menu=p.controls[Theme];[menu selectItemAtIndex:t];[p edit:menu];
        for(int dark=0;dark<2;dark++){
            p.modes.selectedSegment=dark;[p switchMode:nil];[p reset:nil];
            if(p.sample.dark!=dark||[p.values[Theme] unsignedIntegerValue]!=t)return 9;
            if([p.controls[Opacity] intValue]!=(dark?100:61)||[p.controls[Shine] intValue]!=(dark?65:7))return 10;
            for(int i=0;i<OptionCount;i++){
                NSControl *control=p.controls[i];
                NSInteger actual=i<3?[(NSPopUpButton*)control indexOfSelectedItem]:control.integerValue;
                if(actual!=[p.values[i] integerValue])return 7;
            }
        }
    }
    p.selected=[p.data[@"defaults"][Theme] unsignedIntegerValue];[p switchMode:nil];
    NSView *view=p.window.contentView;
    NSBitmapImageRep *bmp=[view bitmapImageRepForCachingDisplayInRect:view.bounds];
    [view cacheDisplayInRect:view.bounds toBitmapImageRep:bmp];
    return [[bmp representationUsingType:NSBitmapImageFileTypePNG properties:@{}]writeToFile:@"build/panel.png" atomically:YES]?0:5;
#else
    [NSApp activateIgnoringOtherApps:YES];
    if([NSApp runModalForWindow:p.window]!=NSModalResponseOK)return 0;
    NSMutableDictionary *store=[@{@"selected":@(p.selected)} mutableCopy];
    for(NSUInteger i=0;i<p.profiles.count;i++){
        if(!validPalettes(p.data,p.profiles[i]))return 3;
        store[@(i).stringValue]=p.profiles[i];
    }
    [prefs setObject:store forKey:@"profiles-v4"];[prefs synchronize];
    NSData *result=[NSJSONSerialization dataWithJSONObject:p.profiles[p.selected] options:0 error:nil];
    fwrite(result.bytes,1,result.length,stdout);return 0;
#endif
}}
