#define PEACH_TEST 1
#import "../src/Launcher.m"
#include <assert.h>
int main(int argc,char **argv){@autoreleasepool{
    NSString *dir=@"build/KittySkin.app/Contents/Resources";
    NSDictionary *c=loadCatalog(dir);
    assert(c&&validOptions(c,c[@"defaults"]));
    NSArray *defaults=@[@1,@4,@3,@61,@48,@32,@7,@1,@1,@1,@1];
    assert([defaults isEqual:c[@"defaults"]]);
    assert([c[@"themes"][[defaults[Theme] intValue]][@"name"] isEqual:@"蓝莓酸奶"]);
    assert([c[@"colors"][[defaults[Mine] intValue]][@"name"] isEqual:@"晴空蓝"]);
    assert([c[@"colors"][[defaults[Reply] intValue]][@"name"] isEqual:@"香芋紫"]);
    NSDictionary *caramel=c[@"themes"][4];
    assert([caramel[@"name"] isEqual:@"焦糖小熊"]);
    assert([c[@"colors"][[caramel[@"bot"] intValue]][@"name"] isEqual:@"奶油黄"]);
    NSArray *night=@[@0,@0,@1,@100,@50,@32,@65,@1,@1,@1,@1];
    assert([night isEqual:c[@"darkDefaults"]]);
    NSDictionary *pair=defaultPalettes(c);
    NSString *css=makeCSS(dir,c,pair);
    assert(!makeCSS(dir,c,@{@"light":defaults}));
    assert([css containsString:@"--ps-opacity:100%;--ps-pattern:17%;--ps-round:32px;--ps-shine:65%;"]);
    assert([css containsString:@"--ps-mine:#733755;"] && [css containsString:@"--ps-bot:#584931;"]);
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
    NSString *scoped=makeCSS(dir,c,@{@"light":c[@"min"],@"dark":night});
    assert([scoped containsString:@"@scope (:root.dark"]);
    if(argc==3)[scoped writeToFile:[NSString stringWithUTF8String:argv[2]] atomically:YES encoding:NSUTF8StringEncoding error:nil];
    if(argc>=2)[makeCSS(dir,c,pair) writeToFile:[NSString stringWithUTF8String:argv[1]] atomically:YES encoding:NSUTF8StringEncoding error:nil];
    printf("OK: %d theme/color combinations, %d switch states, bounds and URL scope\n",n*m*m,MIN(16,m*m));
}}
