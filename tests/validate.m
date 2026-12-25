#define PEACH_TEST 1
#import "../src/Launcher.m"
#include <assert.h>
int main(int argc,char **argv){@autoreleasepool{
    NSString *dir=@"build/蜜桃苏打·珍珠版.app/Contents/Resources";
    NSDictionary *c=loadCatalog(dir);
    assert(c&&validOptions(c,c[@"defaults"]));
    assert(!validOptions(c,@[]) && !validOptions(c,@[@"x"]));
    assert(!eligible(@{@"type":@"page",@"url":@"https://example.com/"}));
    assert(!eligible(@{@"type":@"frame",@"url":@"app://-/index.html"}));
    assert(eligible(@{@"type":@"page",@"url":@"app://-/index.html?initialRoute=home"}));
    int n=(int)[c[@"themes"] count],m=(int)[c[@"colors"] count];
    for(int i=0;i<n;i++)for(int u=0;u<m;u++)for(int a=0;a<m;a++) @autoreleasepool{
        NSMutableArray *v=[c[@"defaults"] mutableCopy];v[Theme]=@(i);v[Mine]=@(u);v[Reply]=@(a);
        int flags=(a+m*u)%16; for(int j=0;j<4;j++)v[j+Faces]=@((flags>>j)&1);
        NSString *s=makeCSS(dir,c,v);
        assert(s.length>10000&&s.length<200000);
        assert([s containsString:c[@"themes"][i][@"light"][@"rail"]]);
        assert([s containsString:c[@"colors"][a][@"light"][@"fill"]]);
        assert([s containsString:c[@"colors"][u][@"dark"][@"side"]]);
        int j=0;
        for(NSString *k in @[@"portraits",@"activity",@"reading",@"motion"]){
            assert([s containsString:[@"/*::" stringByAppendingString:k]]==[v[Faces+j] boolValue]);j++;
        }
        v[Opacity]=@101;assert(!makeCSS(dir,c,v));
    }
    for(NSArray *v in @[c[@"min"],c[@"max"],c[@"defaults"]]){
        NSString *s=makeCSS(dir,c,v);
        assert(s.length&&[payload(s) containsString:@"document.adoptedStyleSheets"]);
    }
    if(argc==2)[makeCSS(dir,c,c[@"defaults"]) writeToFile:[NSString stringWithUTF8String:argv[1]] atomically:YES encoding:NSUTF8StringEncoding error:nil];
    printf("OK: %d theme/color combinations, %d switch states, bounds and URL scope\n",n*m*m,MIN(16,m*m));
}}
