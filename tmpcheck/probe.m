#import <AppKit/AppKit.h>
typedef int C;extern C CGSMainConnectionID(void);extern CFArrayRef CGSCopySpacesForWindows(C,int,CFArrayRef);extern CFArrayRef CGSCopyManagedDisplaySpaces(C);
int main(int c,char**v){@autoreleasepool{C k=CGSMainConnectionID();
 NSArray*ds=CFBridgingRelease(CGSCopyManagedDisplaySpaces(k));NSMutableDictionary*n=[NSMutableDictionary new];id cur=nil;int i=0;
 for(NSDictionary*d in ds){cur=d[@"Current Space"][@"id64"];for(NSDictionary*s in d[@"Spaces"]){i++;n[s[@"id64"]]=[NSString stringWithFormat:@"%d(%@)",i,[s[@"type"] intValue]==4?@"full":@"desktop"];}}
 printf("spaces=%d current=%s\n",i,[n[cur]?:@"?" UTF8String]);
 NSArray*ws=CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionAll,kCGNullWindowID));
 for(NSDictionary*w in ws){if(![@[@"ReopenCI",@"Electron"] containsObject:w[(id)kCGWindowOwnerName]?:@""]||[w[(id)kCGWindowLayer] intValue]!=0)continue;NSDictionary*b=w[(id)kCGWindowBounds];if([b[@"Width"] intValue]<400||[b[@"Height"] intValue]<300)continue;
  NSArray*sp=CFBridgingRelease(CGSCopySpacesForWindows(k,7,(__bridge CFArrayRef)@[w[(id)kCGWindowNumber]]));NSMutableArray*o=[NSMutableArray new];for(id s in sp)[o addObject:n[s]?:[s description]];
  printf("  window %dx%d at %d,%d onscreen=%d space=%s\n",[b[@"Width"] intValue],[b[@"Height"] intValue],[b[@"X"] intValue],[b[@"Y"] intValue],[w[(id)kCGWindowIsOnscreen] intValue],[[o componentsJoinedByString:@","] UTF8String]);}
}}
