#import <AppKit/AppKit.h>
static NSColor *hex(int n) { return [NSColor colorWithSRGBRed:(n>>16)/255. green:(n>>8&255)/255. blue:(n&255)/255. alpha:1];}
static void box(float x,float y,float w,float h,float r,int c){
 [hex(c) setFill];[[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(x,y,w,h) xRadius:r yRadius:r]fill];
}
static void draw(int size, NSString *name){
 NSBitmapImageRep *b=[[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:size pixelsHigh:size bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
 [NSGraphicsContext saveGraphicsState];[NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:b]];
 NSAffineTransform *t=[NSAffineTransform transform];[t scaleBy:size/1024.];[t concat];
 box(89,82,846,842,200,0xa991ce);
 box(89,101,846,834,200,0xe3d4ff);
 box(90,105,844,817,200,0xd7bffa);
 box(337,239,458,363,148,0xb188c8);box(599,206,196,179,40,0xb188c8);
 box(337,257,458,363,148,0xffa2b5);box(599,223,196,178,40,0xffa2b5);
 box(337,281,458,339,148,0xffc5d0);box(617,250,178,170,35,0xffc5d0);
 box(211,399,496,362,158,0xbf91b5);box(211,577,164,183,42,0xbf91b5);
 box(211,419,496,362,158,0xf6e7e4);box(211,597,164,184,42,0xf6e7e4);
 box(211,446,496,335,158,0xfffbf4);box(211,597,164,184,42,0xfffbf4);
 box(342,568,47,71,24,0x5c427b);box(534,568,47,71,24,0x5c427b);
 box(295,537,76,30,15,0xffb4bc);box(554,537,76,30,15,0xffb4bc);
 NSBezierPath *p=[NSBezierPath bezierPath];[p moveToPoint:NSMakePoint(425,574)];[p curveToPoint:NSMakePoint(490,574) controlPoint1:NSMakePoint(441,544) controlPoint2:NSMakePoint(474,544)];p.lineWidth=17;p.lineCapStyle=NSLineCapStyleRound;[hex(0x5c427b)setStroke];[p stroke];
 box(757,708,65,65,33,0xb2f0da);
 [NSGraphicsContext restoreGraphicsState];
 [[b representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:name atomically:YES];
}
int main(){@autoreleasepool{
 for(NSNumber *n in @[@16,@32,@128,@256,@512])for(int j=1;j<=2;j++)draw(n.intValue*j,[NSString stringWithFormat:@"build/KittySkin.iconset/icon_%@x%@%@.png",n,n,j==1?@"":@"@2x"]);
}}
