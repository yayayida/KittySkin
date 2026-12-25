#import "Theme.h"
static NSString *readAsset(NSString *dir,NSString *file){
    return [NSString stringWithContentsOfFile:[dir stringByAppendingPathComponent:file] encoding:NSUTF8StringEncoding error:nil];
}
static NSString *makeCSS(NSString *dir,NSDictionary *c,NSArray *v) {
    if(!validOptions(c,v))return nil;
    NSString *base=readAsset(dir,@"base.css"),*coat=readAsset(dir,@"pearl.css");
    if(!base.length||!coat.length)return nil;
    NSMutableString *css=[NSMutableString stringWithString:@":root{"];
    for(NSString *key in @[@"kitty",@"bunny"]){
        NSString *name=[key isEqual:@"kitty"]?@"hello-kitty.webp":@"bunnies.webp";
        NSData *img=[NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:name]];
        if(!img.length)return nil;
        [css appendFormat:@"--ps-%@:url(\"data:image/webp;base64,%@\");",key,[img base64EncodedStringWithOptions:0]];
    }
    [css appendString:@"}"];
    for(NSString *mode in @[@"light",@"dark"]){
        BOOL dark=[mode isEqual:@"dark"];
        NSDictionary *user=c[@"colors"][[v[Mine] intValue]][mode],*bot=c[@"colors"][[v[Reply] intValue]][mode];
        NSMutableDictionary *tokens=[c[mode] mutableCopy];
        [tokens addEntriesFromDictionary:c[@"themes"][[v[Theme] intValue]][mode]];
        [tokens addEntriesFromDictionary:@{@"mine":user[@"fill"],@"myside":user[@"side"],@"myink":user[@"ink"],
            @"bot":bot[@"fill"],@"botside":bot[@"side"],@"botink":bot[@"ink"]}];
        [css appendString:dark?@":root[data-theme=dark],:root.dark,[data-theme=dark]{":@":root,[data-theme=light]{"];
        for(NSString *k in [tokens.allKeys sortedArrayUsingSelector:@selector(compare:)])
            [css appendFormat:@"--ps-%@:%@;",k,tokens[k]];
        [css appendFormat:@"--ps-opacity:%d%%;--ps-pattern:%d%%;--ps-round:%dpx;--ps-shine:%d%%;}",
           [v[Opacity] intValue], [v[PatternAmount] intValue]*(dark?34:100)/100, [v[Radius] intValue], [v[Shine] intValue]];
    }
    [css appendString:base];
    NSArray *parts=[coat componentsSeparatedByString:@"/*::"];
    if(parts.count!=5)return nil;
    [css appendString:parts[0]];
    for(int i=1;i<5;i++)if([v[Faces+i-1] boolValue])[css appendFormat:@"/*::%@",parts[i]];
    return css;
}
