#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

static NSString * const kPrefs = @"com.bloxstrap.ios";
static UIWindow *gWindow;
static UIView *gPanel;
static UIButton *gBubble;
static UITextView *gFlagsView;
static UILabel *gStatus;

static UIColor *GlassColor(void) {
    if (@available(iOS 13.0, *)) return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *t) {
        return [UIColor colorWithWhite:(t.userInterfaceStyle == UIUserInterfaceStyleDark ? 0.10 : 0.96) alpha:0.76];
    }];
    return [[UIColor blackColor] colorWithAlphaComponent:0.72];
}

static UIButton *MakeButton(NSString *title, CGRect frame, id target, SEL action) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = frame;
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    b.backgroundColor = [[UIColor systemPurpleColor] colorWithAlphaComponent:0.28];
    b.layer.cornerRadius = 11;
    b.layer.borderWidth = 0.6;
    b.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.22].CGColor;
    [b setTitleColor:UIColor.labelColor forState:UIControlStateNormal];
    [b addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

@interface BloxstrapController : NSObject
+ (instancetype)shared;
- (void)show;
@end

@implementation BloxstrapController

+ (instancetype)shared {
    static BloxstrapController *c; static dispatch_once_t once;
    dispatch_once(&once, ^{ c = [BloxstrapController new]; });
    return c;
}

- (void)status:(NSString *)s {
    gStatus.text = s;
}

- (void)hidePanel {
    gPanel.hidden = YES;
    gBubble.hidden = NO;
}

- (void)showPanel {
    gPanel.hidden = NO;
    gBubble.hidden = YES;
}

- (void)apply {
    NSString *flags = gFlagsView.text ?: @"";
    [[NSUserDefaults standardUserDefaults] setObject:flags forKey:@"flags"];
    [[NSUserDefaults standardUserDefaults] setObject:@"performance" forKey:@"preset"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self status:@"Đã lưu cấu hình trên thiết bị. FastFlags chưa được áp dụng vào engine."];
}

- (void)choosePerformance {
    [[NSUserDefaults standardUserDefaults] setObject:@"performance" forKey:@"preset"];
    [self status:@"Đã chọn Performance. Cần FastFlags tương thích để thay đổi đồ họa game."];
}

- (void)chooseGreySky {
    [[NSUserDefaults standardUserDefaults] setObject:@"grey-sky" forKey:@"preset"];
    [self status:@"Đã chọn Grey Sky. Chưa có flag xác thực cho phiên bản Roblox này."];
}

- (void)rejoin {
    [self status:@"Hãy thoát Roblox và mở lại để vào phiên mới. Tweak không tự chọn lại server."];
}

- (void)show {
    if (gWindow) return;

    CGRect bounds = UIScreen.mainScreen.bounds;
    gWindow = [[UIWindow alloc] initWithFrame:bounds];
    gWindow.windowLevel = UIWindowLevelAlert + 2;
    gWindow.backgroundColor = UIColor.clearColor;
    gWindow.userInteractionEnabled = YES;
    gWindow.rootViewController = [UIViewController new];
    gWindow.rootViewController.view.backgroundColor = UIColor.clearColor;

    gBubble = [UIButton buttonWithType:UIButtonTypeSystem];
    gBubble.frame = CGRectMake(18, bounds.size.height * 0.42, 54, 54);
    gBubble.layer.cornerRadius = 27;
    gBubble.backgroundColor = [[UIColor systemPurpleColor] colorWithAlphaComponent:0.78];
    [gBubble setTitle:@"B" forState:UIControlStateNormal];
    [gBubble setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    gBubble.titleLabel.font = [UIFont boldSystemFontOfSize:23];
    [gBubble addTarget:self action:@selector(showPanel) forControlEvents:UIControlEventTouchUpInside];
    [gWindow addSubview:gBubble];

    CGFloat w = MIN(bounds.size.width - 32, 330);
    CGFloat h = 390;
    gPanel = [[UIView alloc] initWithFrame:CGRectMake((bounds.size.width-w)/2, (bounds.size.height-h)/2, w, h)];
    gPanel.backgroundColor = GlassColor();
    gPanel.layer.cornerRadius = 22;
    gPanel.layer.borderWidth = 0.8;
    gPanel.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.28].CGColor;
    gPanel.layer.shadowColor = UIColor.blackColor.CGColor;
    gPanel.layer.shadowOpacity = 0.28;
    gPanel.layer.shadowRadius = 18;
    gPanel.layer.shadowOffset = CGSizeMake(0, 8);

    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial];
    UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
    blurView.frame = gPanel.bounds;
    blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    blurView.layer.cornerRadius = 22;
    blurView.clipsToBounds = YES;
    [gPanel addSubview:blurView];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(18, 13, w-90, 28)];
    title.text = @"Bloxstrap";
    title.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBold];
    title.textColor = UIColor.labelColor;
    [gPanel addSubview:title];

    UIButton *hide = MakeButton(@"Ẩn", CGRectMake(w-66, 12, 48, 30), self, @selector(hidePanel));
    [gPanel addSubview:hide];

    UILabel *sub = [[UILabel alloc] initWithFrame:CGRectMake(18, 43, w-36, 18)];
    sub.text = @"ROBLOX • PERFORMANCE MENU";
    sub.font = [UIFont systemFontOfSize:9 weight:UIFontWeightMedium];
    sub.textColor = UIColor.secondaryLabelColor;
    [gPanel addSubview:sub];

    [gPanel addSubview:MakeButton(@"Performance", CGRectMake(16, 72, (w-40)/2, 38), self, @selector(choosePerformance))];
    [gPanel addSubview:MakeButton(@"Grey Sky", CGRectMake(24+(w-40)/2, 72, (w-40)/2, 38), self, @selector(chooseGreySky))];

    UILabel *fl = [[UILabel alloc] initWithFrame:CGRectMake(18, 120, w-36, 20)];
    fl.text = @"FastFlags (JSON)";
    fl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    fl.textColor = UIColor.labelColor;
    [gPanel addSubview:fl];

    gFlagsView = [[UITextView alloc] initWithFrame:CGRectMake(16, 143, w-32, 145)];
    gFlagsView.backgroundColor = [[UIColor secondarySystemBackgroundColor] colorWithAlphaComponent:0.72];
    gFlagsView.layer.cornerRadius = 12;
    gFlagsView.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
    gFlagsView.textColor = UIColor.labelColor;
    gFlagsView.text = [[NSUserDefaults standardUserDefaults] stringForKey:@"flags"] ?: @"{\n  \n}";
    [gPanel addSubview:gFlagsView];

    [gPanel addSubview:MakeButton(@"Apply", CGRectMake(16, 298, (w-40)/2, 38), self, @selector(apply))];
    [gPanel addSubview:MakeButton(@"Rejoin", CGRectMake(24+(w-40)/2, 298, (w-40)/2, 38), self, @selector(rejoin))];

    gStatus = [[UILabel alloc] initWithFrame:CGRectMake(18, 344, w-36, 38)];
    gStatus.font = [UIFont systemFontOfSize:10];
    gStatus.textColor = UIColor.secondaryLabelColor;
    gStatus.numberOfLines = 2;
    gStatus.text = @"Bản giao diện thử nghiệm • Chưa ghi FastFlags vào Roblox.";
    [gPanel addSubview:gStatus];

    [gWindow addSubview:gPanel];
    gWindow.hidden = NO;
}
@end

%ctor {
    @autoreleasepool {
        NSString *bundle = NSBundle.mainBundle.bundleIdentifier;
        if (![bundle isEqualToString:@"com.roblox.client"]) return;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [[BloxstrapController shared] show];
        });
    }
}
