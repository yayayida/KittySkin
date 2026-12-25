#import <Foundation/Foundation.h>

// Each appearance has its own preference vector.
// Store integers only. No free-form styles, scripts or remote resources.
enum { Theme, Mine, Reply, Opacity, PatternAmount, Radius, Shine, Faces, Activity, Reading, Motion, OptionCount };
static inline NSDictionary *loadCatalog(NSString *dir) {
    NSData *d=[NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:@"themes.json"]];
    NSDictionary *c=d?[NSJSONSerialization JSONObjectWithData:d options:0 error:nil]:nil;
    if(![c isKindOfClass:NSDictionary.class])return nil;
    for(NSString *k in @[@"min",@"max",@"defaults",@"darkDefaults"])
        if(![c[k] isKindOfClass:NSArray.class]||[c[k] count]!=OptionCount)return nil;
    for(NSString *k in @[@"themes",@"colors"])
        if(![c[k] isKindOfClass:NSArray.class]||![c[k] count])return nil;
    NSInteger lastColor=[c[@"colors"] count]-1;
    if([c[@"max"][Theme] integerValue]!=[c[@"themes"] count]-1 ||
       [c[@"max"][Mine] integerValue]!=lastColor || [c[@"max"][Reply] integerValue]!=lastColor)return nil;
    for(NSDictionary *t in c[@"themes"]) {
        if(![t isKindOfClass:NSDictionary.class])return nil;
        for(NSString *k in @[@"mine",@"bot"])
            if(![t[k] isKindOfClass:NSNumber.class]||[t[k] integerValue]<0||[t[k] integerValue]>lastColor)return nil;
    }
    return c;
}
static inline BOOL validOptions(NSDictionary *c, NSArray *v) {
    if(![v isKindOfClass:NSArray.class] || v.count!=OptionCount)return NO;
    for (int i=0;i<OptionCount;i++){
        if(![v[i] isKindOfClass:NSNumber.class] || [v[i] doubleValue]!=[v[i] intValue] ||
           [v[i] intValue]<[c[@"min"][i] intValue] || [v[i] intValue]>[c[@"max"][i] intValue])return NO;
    }
    return YES;
}

static inline NSDictionary *defaultPalettes(NSDictionary *c) {
    return c ? @{@"light":c[@"defaults"],@"dark":c[@"darkDefaults"]} : nil;
}
static inline BOOL validPalettes(NSDictionary *c, NSDictionary *pair) {
    return [pair isKindOfClass:NSDictionary.class] && validOptions(c,pair[@"light"]) && validOptions(c,pair[@"dark"]);
}
