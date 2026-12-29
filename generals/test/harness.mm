// Simulator harness: runs the real setup screen without the game engine.
#import <UIKit/UIKit.h>
#include "GXSetup.h"

@interface NSObject (GXHarness)
- (void)primaryTapped;
- (UITextField *)link;
- (NSInteger)state;
- (UILabel *)progressLabel;
- (UILabel *)messageLabel;
@end

// Same class name as SDL's delegate, so the background-session hook is exercised too.
@interface SDLUIKitDelegate : UIResponder <UIApplicationDelegate>
@end
@implementation SDLUIKitDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
	NSLog(@"GXTEST hook=%d", [self respondsToSelector:@selector(application:handleEventsForBackgroundURLSession:completionHandler:)]);
	[self performSelector:@selector(runSetup) withObject:nil afterDelay:0];
	return YES;
}
- (UIViewController *)screen {
	for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
		for (UIWindow *w in ((UIWindowScene *)s).windows)
			if ([w.rootViewController respondsToSelector:@selector(primaryTapped)]) return w.rootViewController;
	return nil;
}
- (void)tap { [(id)self.screen primaryTapped]; }
- (void)report {
	id s = self.screen;
	NSLog(@"GXTEST state=%ld progress=%@ message=%@", (long)[s state], [s progressLabel].text, [s messageLabel].text);
}
- (void)runSetup {
	NSDictionary *env = NSProcessInfo.processInfo.environment;
	if (env[@"GX_URL"]) {
		[NSTimer scheduledTimerWithTimeInterval:2 repeats:NO block:^(NSTimer *t) {
			[(id)self.screen link].text = env[@"GX_URL"];
			[self tap];
		}];
		if (env[@"GX_PAUSE"]) for (NSNumber *at in @[@12, @20])
			[NSTimer scheduledTimerWithTimeInterval:at.doubleValue repeats:NO block:^(NSTimer *t) { [self tap]; }];
	}
	[NSTimer scheduledTimerWithTimeInterval:1 repeats:YES block:^(NSTimer *t) { [self report]; }];
	GXRunSetup(NSBundle.mainBundle.bundlePath.fileSystemRepresentation);
}
@end

int main(int argc, char *argv[]) {
	@autoreleasepool { return UIApplicationMain(argc, argv, nil, @"SDLUIKitDelegate"); }
}
