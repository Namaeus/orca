#import <AppKit/AppKit.h>
__attribute__((constructor)) static void i(void){@autoreleasepool{
 if(![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"dev.reopencheck.ci"])return;
 const char*d=getenv("CHECK_DO");NSString*a=d?@(d):@"";
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,9*NSEC_PER_SEC),dispatch_get_main_queue(),^{
  NSWindow*w=nil;for(NSWindow*x in NSApp.windows)if(x.isVisible&&x.frame.size.width>400){w=x;break;}
  if([a isEqual:@"full"]&&!(w.styleMask&NSWindowStyleMaskFullScreen))[w toggleFullScreen:nil];
  if([a isEqual:@"mini"])[w miniaturize:nil];
  if([a isEqual:@"move"])[w setFrame:NSMakeRect(140,120,900,640) display:YES];});
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,20*NSEC_PER_SEC),dispatch_get_main_queue(),^{[NSApp terminate:nil];});
}}
