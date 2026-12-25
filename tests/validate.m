#define KITTYSKIN_TEST 1
#import "../src/Launcher.m"
#import "../src/Entry.m"
#include <assert.h>
int main(int argc,char **argv){@autoreleasepool{
    NSString *dir=@"build/KittySkin.app/Contents/Resources";
    NSDictionary *info=[NSDictionary dictionaryWithContentsOfFile:[dir.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"Info.plist"]];
    NSString *usage=info[@"NSMicrophoneUsageDescription"];
    assert([usage isKindOfClass:NSString.class] && usage.length>0);
    NSDictionary *c=loadCatalog(dir);
    assert(actionFor(launchMode(@[],0),NO)==Start);
    assert(actionFor(launchMode(@[],0),YES)==Focus);
    assert(actionFor(launchMode(@[],kCGEventFlagMaskAlternate),NO)==Configure);
    assert(actionFor(launchMode(@[],kCGEventFlagMaskAlternate),YES)==Configure);
    assert(actionFor(launchMode(@[@"--settings"],0),NO)==Configure);
    assert(actionFor(launchMode(@[@"--check"],kCGEventFlagMaskAlternate),YES)==Check);
    assert(c&&validOptions(c,c[@"defaults"]));
    NSArray *defaults=@[@3,@0,@6,@61,@48,@32,@7,@1,@1,@1,@1];
    assert([defaults isEqual:c[@"defaults"]]);
    assert([c[@"themes"][[defaults[Theme] intValue]][@"name"] isEqual:@"草莓牛乳"]);
    assert([c[@"colors"][[defaults[Mine] intValue]][@"name"] isEqual:@"蜜桃粉"]);
    assert([c[@"colors"][[defaults[Reply] intValue]][@"name"] isEqual:@"奶白色"]);
    NSDictionary *caramel=c[@"themes"][4];
    assert([caramel[@"name"] isEqual:@"焦糖小熊"]);
    assert([c[@"colors"][[caramel[@"bot"] intValue]][@"name"] isEqual:@"奶油黄"]);
    NSArray *night=@[@3,@0,@6,@100,@50,@32,@65,@1,@1,@1,@1];
    assert([night isEqual:c[@"darkDefaults"]]);
    NSDictionary *pair=defaultPalettes(c);
    NSString *css=makeCSS(dir,c,pair);
    assert(!makeCSS(dir,c,@{@"light":defaults}));
    assert([css containsString:@"--ps-opacity:100%;--ps-pattern:17%;--ps-round:32px;--ps-shine:65%;"]);
    assert([css containsString:[@"--ps-mine:" stringByAppendingString:c[@"colors"][0][@"dark"][@"fill"]]]);
    assert([css containsString:[@"--ps-bot:" stringByAppendingString:c[@"colors"][6][@"dark"][@"fill"]]]);
    assert([css containsString:@"--ps-opacity:61%;--ps-pattern:48%;--ps-round:32px;--ps-shine:7%;"]);
    assert(!validOptions(c,@[]) && !validOptions(c,@[@"x"]));
    assert(!eligible(@{@"type":@"page",@"url":@"https://example.com/"}));
    assert(!eligible(@{@"type":@"frame",@"url":@"app://-/index.html"}));
    assert(eligible(@{@"type":@"page",@"url":@"app://-/index.html?initialRoute=home"}));
    int n=(int)[c[@"themes"] count],m=(int)[c[@"colors"] count];
    for(int i=0;i<n;i++)for(int u=0;u<m;u++)for(int a=0;a<m;a++) @autoreleasepool{
        NSMutableArray *v=[c[@"defaults"] mutableCopy];v[Theme]=@(i);v[Mine]=@(u);v[Reply]=@(a);
        int flags=(a+m*u)%16; for(int j=0;j<4;j++)v[j+Faces]=@((flags>>j)&1);
        NSString *s=makeCSS(dir,c,(@{@"light":v,@"dark":v}));
        assert(s.length>10000&&s.length<200000);
        assert([s containsString:c[@"themes"][i][@"light"][@"rail"]]);
        assert([s containsString:c[@"colors"][a][@"light"][@"fill"]]);
        assert([s containsString:c[@"colors"][u][@"dark"][@"side"]]);
        int j=0;
        for(NSString *k in @[@"portraits",@"activity",@"reading",@"motion"]){
            assert([s containsString:[@"/*::" stringByAppendingString:k]]==[v[Faces+j] boolValue]);j++;
        }
        v[Opacity]=@101;assert(!makeCSS(dir,c,(@{@"light":v,@"dark":v})));
    }
    for(NSArray *v in @[c[@"min"],c[@"max"],c[@"defaults"]]){
        NSString *s=makeCSS(dir,c,(@{@"light":v,@"dark":v}));
        assert(s.length&&[payload(s) containsString:@"document.adoptedStyleSheets"]);
    }
    for(int i=0;i<n;i++){
        NSDictionary *options=palettesForTheme(c,i);
        assert(validPalettes(c,options));
        for(NSString *mode in @[@"light",@"dark"]){
            NSArray *v=options[mode], *base=[mode isEqual:@"dark"]?night:defaults;
            assert([v[Theme] intValue]==i);
            assert([v[Mine] isEqual:c[@"themes"][i][@"mine"]]);
            assert([v[Reply] isEqual:c[@"themes"][i][@"bot"]]);
            for(int k=Opacity;k<OptionCount;k++)assert([v[k] isEqual:base[k]]);
        }
        NSString *style=makeCSS(dir,c,options);
        assert([style containsString:@"--ps-opacity:61%;--ps-pattern:48%;--ps-round:32px;--ps-shine:7%;"]);
        assert([style containsString:@"--ps-opacity:100%;--ps-pattern:17%;--ps-round:32px;--ps-shine:65%;"]);
    }
    NSArray *profiles=loadProfiles(c,nil,nil);
    profiles[2][@"light"][Shine]=@44;
    NSDictionary *saved=@{@"2":profiles[2]};
    NSUserDefaults *prefs=[[NSUserDefaults alloc]initWithSuiteName:@"io.github.yayayida.kittyskin.tests"];
    assert([lastPalette(c,prefs) isEqual:pair]);
    [prefs registerDefaults:@{@"profiles-v4":@{@"selected":@2,@"2":profiles[2]}}];
    assert([lastPalette(c,prefs) isEqual:profiles[2]]);
    NSArray *reloaded=loadProfiles(c,saved,nil);
    assert([reloaded[2][@"light"][Shine] intValue]==44);
    assert([reloaded[2][@"dark"][Shine] intValue]==65);
    assert([reloaded[3] isEqual:pair]);
    NSMutableArray *off=[defaults mutableCopy];
    for(int k=Faces;k<OptionCount;k++)off[k]=@0;
    NSString *scoped=makeCSS(dir,c,@{@"light":off,@"dark":night});
    assert([scoped containsString:@"@scope (:root.dark"]);
    if(argc==3)[scoped writeToFile:[NSString stringWithUTF8String:argv[2]] atomically:YES encoding:NSUTF8StringEncoding error:nil];
    if(argc>=2)[makeCSS(dir,c,pair) writeToFile:[NSString stringWithUTF8String:argv[1]] atomically:YES encoding:NSUTF8StringEncoding error:nil];
    printf("OK: %d theme/color combinations, %d switch states, bounds and URL scope\n",n*m*m,MIN(16,m*m));
}}
