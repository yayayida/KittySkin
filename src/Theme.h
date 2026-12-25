#import <Foundation/Foundation.h>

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

// Theme colors, per-mode controls.
static inline NSDictionary *palettesForTheme(NSDictionary *c,NSUInteger index) {
    if(index>=[c[@"themes"] count])return nil;
    NSDictionary *t=c[@"themes"][index];
    NSMutableArray *light=[c[@"defaults"] mutableCopy], *dark=[c[@"darkDefaults"] mutableCopy];
    for(NSMutableArray *v in @[light,dark]){
        v[Theme]=@(index);v[Mine]=t[@"mine"];v[Reply]=t[@"bot"];
    }
    return @{@"light":light,@"dark":dark};
}
static inline NSDictionary *defaultPalettes(NSDictionary *c) {
    return palettesForTheme(c,[c[@"defaults"][Theme] unsignedIntegerValue]);
}
static inline BOOL validPalettes(NSDictionary *c, NSDictionary *pair) {
    return [pair isKindOfClass:NSDictionary.class] && validOptions(c,pair[@"light"]) &&
        validOptions(c,pair[@"dark"]) && [pair[@"light"][Theme] isEqual:pair[@"dark"][Theme]];
}

static inline NSMutableArray *loadProfiles(NSDictionary *c, NSDictionary *saved, NSDictionary *legacy){
    NSMutableArray *profiles=[NSMutableArray array];
    for(NSUInteger i=0;i<[c[@"themes"] count];i++){
        NSDictionary *pair=palettesForTheme(c,i);
        for(NSString *mode in @[@"light",@"dark"]){
            NSArray *v=[saved[@(i).stringValue] isKindOfClass:NSDictionary.class]?saved[@(i).stringValue][mode]:nil;
            if(!v)v=legacy[mode];
            if(validOptions(c,v)&&[v[Theme] unsignedIntegerValue]==i)[pair[mode] setArray:v];
        }
        [profiles addObject:pair];
    }
    return profiles;
}

static inline NSUserDefaults *preferences(void){
    NSString *domain=@"io.github.yayayida.kittyskin";
    if([NSBundle.mainBundle.bundleIdentifier isEqual:domain])return NSUserDefaults.standardUserDefaults;
    return [[NSUserDefaults alloc]initWithSuiteName:domain];
}
static inline NSArray *readProfiles(NSDictionary *catalog,NSUserDefaults *prefs,NSUInteger *index){
    NSDictionary *saved=[prefs dictionaryForKey:@"profiles-v4"];
    NSDictionary *legacy=[prefs dictionaryForKey:@"palettes-v3"];
    NSArray *v2=[prefs arrayForKey:@"palette-v2"];
    if(!legacy&&validOptions(catalog,v2))legacy=@{@"light":v2};
    NSArray *profiles=loadProfiles(catalog,saved,saved?nil:legacy);
    NSNumber *last=saved[@"selected"];
    BOOL valid=[last isKindOfClass:NSNumber.class]&&last.unsignedIntegerValue<profiles.count;
    *index=valid?last.unsignedIntegerValue:[catalog[@"defaults"][Theme] unsignedIntegerValue];
    return profiles;
}
