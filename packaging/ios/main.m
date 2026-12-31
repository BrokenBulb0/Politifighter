#import <UIKit/UIKit.h>
#import <TargetConditionals.h>
#import <WebKit/WebKit.h>

@interface GameSurface : UIViewController <WKNavigationDelegate, WKScriptMessageHandler>
@property(nonatomic,strong) WKWebView *browser;
@property(nonatomic,strong) UIImpactFeedbackGenerator *impact;
@property(nonatomic,strong) NSURL *rootURL;
@end

@implementation GameSurface
#if TARGET_OS_SIMULATOR
- (void)reportSmoke:(NSString *)state {
    if (![NSProcessInfo.processInfo.arguments containsObject:@"--pf-smoke"]) return;
    NSURL *dir = [NSFileManager.defaultManager URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask].firstObject;
    [state writeToURL:[dir URLByAppendingPathComponent:@"smoke.txt"] atomically:YES encoding:NSUTF8StringEncoding error:nil];
}
- (void)webView:(WKWebView *)view didFailProvisionalNavigation:(WKNavigation *)nav withError:(NSError *)err {
    [self reportSmoke:[NSString stringWithFormat:@"error opening local WebKit page %ld",(long)err.code]];
}
- (void)webView:(WKWebView *)view didFailNavigation:(WKNavigation *)nav withError:(NSError *)err {
    [self reportSmoke:[NSString stringWithFormat:@"error loading local WebKit page %ld",(long)err.code]];
}
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)view {
    [self reportSmoke:@"error WebKit content process stopped"];
}
#endif
- (void)loadView {
    WKWebViewConfiguration *cfg = [WKWebViewConfiguration new];
    cfg.allowsInlineMediaPlayback = YES;
    cfg.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone;
    [cfg.userContentController addScriptMessageHandler:self name:@"pfHaptic"];
    [cfg.userContentController addScriptMessageHandler:self name:@"pfInvite"];
#if TARGET_OS_SIMULATOR
    if ([NSProcessInfo.processInfo.arguments containsObject:@"--pf-smoke"]) {
        [self reportSmoke:@"launch"];
        [cfg.userContentController addScriptMessageHandler:self name:@"pfSmoke"];
        NSURL *script = [NSBundle.mainBundle URLForResource:@"smoke" withExtension:@"js"];
        NSString *test = [NSString stringWithContentsOfURL:script encoding:NSUTF8StringEncoding error:nil];
        if (test) [cfg.userContentController addUserScript:[[WKUserScript alloc] initWithSource:test injectionTime:WKUserScriptInjectionTimeAtDocumentEnd forMainFrameOnly:YES]];
        else [self reportSmoke:@"error missing simulator smoke test"];
    }
#endif
    self.browser = [[WKWebView alloc] initWithFrame:CGRectZero configuration:cfg];
    self.view = self.browser;
    self.browser.opaque = NO;
    self.browser.backgroundColor = [UIColor colorWithRed:.05 green:.06 blue:.15 alpha:1];
    self.browser.navigationDelegate = self;
    self.browser.scrollView.scrollEnabled = NO;
    self.browser.scrollView.bounces = NO;
    self.browser.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    self.browser.multipleTouchEnabled = YES;
    self.impact = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [self.impact prepare];
    self.rootURL = [NSBundle.mainBundle.resourceURL URLByAppendingPathComponent:@"web" isDirectory:YES];
    NSURL *entry = [self.rootURL URLByAppendingPathComponent:@"index.html"];
    [self.browser loadFileURL:entry allowingReadAccessToURL:self.rootURL];
}
- (void)webView:(WKWebView *)view decidePolicyForNavigationAction:(WKNavigationAction *)nav decisionHandler:(void (^)(WKNavigationActionPolicy))reply {
    NSURL *dest = nav.request.URL;
    NSString *prefix = [self.rootURL.path stringByAppendingString:@"/"];
    BOOL local = dest.isFileURL && [dest.URLByStandardizingPath.path hasPrefix:prefix];
    reply(local ? WKNavigationActionPolicyAllow : WKNavigationActionPolicyCancel);
}
- (void)userContentController:(WKUserContentController *)controller didReceiveScriptMessage:(WKScriptMessage *)message {
#if TARGET_OS_SIMULATOR
    if (message.frameInfo.mainFrame && [message.name isEqual:@"pfSmoke"] && [message.body isKindOfClass:NSString.class]) {
        NSString *state = message.body;
        NSURL *dir = [NSFileManager.defaultManager URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask].firstObject;
        [self reportSmoke:state];
        if ([@[@"home",@"fight",@"pause"] containsObject:state]) {
            NSURL *file = [dir URLByAppendingPathComponent:[state stringByAppendingString:@".png"]];
            [self.browser takeSnapshotWithConfiguration:nil completionHandler:^(UIImage *img, NSError *err) {
                BOOL written = img && [UIImagePNGRepresentation(img) writeToURL:file atomically:YES];
                // Only the three known state names can enter this branch.
                NSString *ack = [NSString stringWithFormat:@"window.pfShotStatus='%@'", written ? state : @"failed"];
                [self.browser evaluateJavaScript:ack completionHandler:nil];
            }];
        }
    }
#endif
    if (message.frameInfo.mainFrame && [message.name isEqual:@"pfInvite"] && [message.body isEqual:@"open"]) {
        NSURL *address = [NSURL URLWithString:@"https://brokenbulb0.github.io/Politifighter/jugar/?sala"];
        [UIApplication.sharedApplication openURL:address options:@{} completionHandler:nil];
        return;
    }
    if (message.frameInfo.mainFrame && [message.name isEqual:@"pfHaptic"] && [message.body isKindOfClass:NSNumber.class]) {
        [self.impact impactOccurredWithIntensity:MIN(1,MAX(0,[message.body doubleValue]))];
        [self.impact prepare];
    }
}
- (BOOL)prefersStatusBarHidden { return YES; }
- (BOOL)prefersHomeIndicatorAutoHidden { return YES; }
- (UIRectEdge)preferredScreenEdgesDeferringSystemGestures { return UIRectEdgeBottom; }
- (UIInterfaceOrientationMask)supportedInterfaceOrientations { return UIInterfaceOrientationMaskLandscape; }
@end

@interface Delegate : UIResponder <UIApplicationDelegate>
@property(nonatomic,strong) UIWindow *window;
@property(nonatomic,strong) GameSurface *game;
@end

@implementation Delegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.game = [GameSurface new];
    self.window.rootViewController = self.game;
    [self.window makeKeyAndVisible];
    return YES;
}
- (void)applicationWillResignActive:(UIApplication *)app {
    [self.game.browser evaluateJavaScript:@"window.dispatchEvent(new Event('blur'))" completionHandler:nil];
}
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        return UIApplicationMain(argc,argv,nil,NSStringFromClass(Delegate.class));
    }
}
