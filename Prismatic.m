
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>

static NSInteger const PRSCardTag = 827463;

static UIView *PRSCard;
static UILabel *PRSTrackLabel;
static NSArray<UIView *> *PRSVisualiserBars;
static NSTimer *PRSPollTimer;
static BOOL PRSIsAnimating = NO;

@interface PRSGradientCard : UIView
@end

@implementation PRSGradientCard

+ (Class)layerClass {
    return CAGradientLayer.class;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CAGradientLayer *gradient = (CAGradientLayer *)self.layer;
    gradient.colors = @[
        (__bridge id)[UIColor colorWithRed:0.10 green:0.06 blue:0.32 alpha:1].CGColor,
        (__bridge id)[UIColor colorWithRed:0.12 green:0.22 blue:0.52 alpha:1].CGColor,
        (__bridge id)[UIColor colorWithRed:0.04 green:0.42 blue:0.55 alpha:1].CGColor
    ];

    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(1, 1);

    self.layer.cornerRadius = 22;
    self.layer.masksToBounds = YES;
}

@end

static UIWindow *PRSGetActiveWindow(void) {
    UIApplication *app = UIApplication.sharedApplication;

    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in app.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;

            UIWindowScene *ws = (UIWindowScene *)scene;

            if (ws.activationState != UISceneActivationStateForegroundActive)
                continue;

            for (UIWindow *window in ws.windows) {
                if (window.isKeyWindow) return window;
            }
        }
    }

    return nil;
}

static NSDictionary *PRSGetNowPlayingInfo(void) {
    Class cls = NSClassFromString(@"MPNowPlayingInfoCenter");
    if (!cls) return nil;

    SEL defaultSelector = sel_registerName("defaultCenter");

    id center = ((id (*)(id, SEL))objc_msgSend)(
        cls, defaultSelector
    );

    if (!center) return nil;

    SEL infoSelector = sel_registerName("nowPlayingInfo");

    return ((id (*)(id, SEL))objc_msgSend)(
        center, infoSelector
    );
}

static void PRSStartAnimation(void) {
    if (PRSIsAnimating) return;
    PRSIsAnimating = YES;

    NSArray *heights = @[@1.8, @2.5, @1.4, @2.9, @2.0, @1.6];
    NSTimeInterval delays[] = {0.0, 0.12, 0.22, 0.08, 0.18, 0.28};

    for (NSUInteger i = 0; i < PRSVisualiserBars.count; i++) {
        UIView *bar = PRSVisualiserBars[i];

        CABasicAnimation *animation =
            [CABasicAnimation animationWithKeyPath:@"transform.scale.y"];

        animation.fromValue = @0.25;
        animation.toValue = heights[i];
        animation.duration = 0.38 + delays[i];
        animation.autoreverses = YES;
        animation.repeatCount = HUGE_VALF;
        animation.timingFunction =
            [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];

        [bar.layer addAnimation:animation forKey:@"PRSBarMotion"];
    }
}

static void PRSStopAnimation(void) {
    if (!PRSIsAnimating) return;
    PRSIsAnimating = NO;

    for (UIView *bar in PRSVisualiserBars) {
        [bar.layer removeAnimationForKey:@"PRSBarMotion"];
        bar.transform = CGAffineTransformIdentity;
    }
}

static void PRSUpdatePlayback(void) {
    if (!PRSCard || !PRSTrackLabel) return;

    NSDictionary *info = PRSGetNowPlayingInfo();

    NSString *title = info[@"title"];
    NSNumber *rate = info[@"PlaybackRate"];

    BOOL hasTrack = [title isKindOfClass:NSString.class] &&
                    title.length > 0;

    BOOL playing = hasTrack && rate.doubleValue > 0.0;

    if (hasTrack) {
        PRSTrackLabel.text = title;
    } else {
        PRSTrackLabel.text = @"NOTHING PLAYING";
    }

    if (playing) {
        PRSStartAnimation();
    } else {
        PRSStopAnimation();
    }
}

static void PRSCreateCard(void) {
    UIWindow *window = PRSGetActiveWindow();
    if (!window) return;

    if ([window viewWithTag:PRSCardTag]) return;

    PRSCard = nil;
    PRSTrackLabel = nil;
    PRSVisualiserBars = nil;

    UIView *container = [[UIView alloc] init];
    container.tag = PRSCardTag;
    container.translatesAutoresizingMaskIntoConstraints = NO;
    container.backgroundColor = UIColor.clearColor;
    container.userInteractionEnabled = NO;

    container.layer.shadowColor = UIColor.cyanColor.CGColor;
    container.layer.shadowOpacity = 0.30;
    container.layer.shadowRadius = 18;
    container.layer.shadowOffset = CGSizeMake(0, 5);

    PRSGradientCard *card = [[PRSGradientCard alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.layer.borderWidth = 1;
    card.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.20].CGColor;

    [container addSubview:card];
    [window addSubview:container];

    UILabel *heading = [[UILabel alloc] init];
    heading.text = @"PRISMATIC";
    heading.textColor = UIColor.whiteColor;
    heading.font = [UIFont systemFontOfSize:15 weight:UIFontWeightHeavy];
    heading.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *track = [[UILabel alloc] init];
    track.text = @"NOTHING PLAYING";
    track.textColor = [UIColor colorWithWhite:1 alpha:0.68];
    track.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
    track.textAlignment = NSTextAlignmentCenter;
    track.lineBreakMode = NSLineBreakByTruncatingTail;
    track.translatesAutoresizingMaskIntoConstraints = NO;

    UIView *dot = [[UIView alloc] init];
    dot.backgroundColor =
        [UIColor colorWithRed:0.35 green:0.95 blue:1 alpha:1];
    dot.layer.cornerRadius = 4;
    dot.translatesAutoresizingMaskIntoConstraints = NO;

    [card addSubview:heading];
    [card addSubview:dot];
    [card addSubview:track];

    UIStackView *visualiser = [[UIStackView alloc] init];
    visualiser.axis = UILayoutConstraintAxisHorizontal;
    visualiser.alignment = UIStackViewAlignmentCenter;
    visualiser.distribution = UIStackViewDistributionEqualSpacing;
    visualiser.spacing = 5;
    visualiser.translatesAutoresizingMaskIntoConstraints = NO;

    NSMutableArray *bars = [NSMutableArray array];

    NSArray *baseHeights = @[@9, @15, @11, @19, @13, @8];

    for (NSNumber *height in baseHeights) {
        UIView *bar = [[UIView alloc] init];
        bar.backgroundColor =
            [UIColor colorWithRed:0.48 green:0.94 blue:1 alpha:1];
        bar.layer.cornerRadius = 2;
        bar.translatesAutoresizingMaskIntoConstraints = NO;

        [visualiser addArrangedSubview:bar];
        [bars addObject:bar];

        [NSLayoutConstraint activateConstraints:@[
            [bar.widthAnchor constraintEqualToConstant:5],
            [bar.heightAnchor constraintEqualToConstant:height.doubleValue]
        ]];
    }

    [card addSubview:visualiser];

    [NSLayoutConstraint activateConstraints:@[
        [container.topAnchor constraintEqualToAnchor:
            window.safeAreaLayoutGuide.topAnchor constant:14],
        [container.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
        [container.widthAnchor constraintEqualToConstant:300],
        [container.heightAnchor constraintEqualToConstant:112],

        [card.topAnchor constraintEqualToAnchor:container.topAnchor],
        [card.bottomAnchor constraintEqualToAnchor:container.bottomAnchor],
        [card.leadingAnchor constraintEqualToAnchor:container.leadingAnchor],
        [card.trailingAnchor constraintEqualToAnchor:container.trailingAnchor],

        [heading.topAnchor constraintEqualToAnchor:card.topAnchor constant:13],
        [heading.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],

        [dot.widthAnchor constraintEqualToConstant:8],
        [dot.heightAnchor constraintEqualToConstant:8],
        [dot.leadingAnchor constraintEqualToAnchor:heading.leadingAnchor constant:-17],
        [dot.centerYAnchor constraintEqualToAnchor:heading.centerYAnchor],

        [visualiser.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],
        [visualiser.topAnchor constraintEqualToAnchor:heading.bottomAnchor constant:9],
        [visualiser.widthAnchor constraintEqualToConstant:55],
        [visualiser.heightAnchor constraintEqualToConstant:23],

        [track.topAnchor constraintEqualToAnchor:visualiser.bottomAnchor constant:5],
        [track.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [track.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18]
    ]];

    PRSCard = container;
    PRSTrackLabel = track;
    PRSVisualiserBars = bars;

    NSLog(@"[Prismatic] Aurora Motion created");

    PRSUpdatePlayback();
}

static void PRSInitialize(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        PRSCreateCard();

        PRSPollTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
            repeats:YES
            block:^(NSTimer *timer) {
                if (!PRSCard.superview) {
                    PRSCreateCard();
                }

                PRSUpdatePlayback();
            }];
    });

    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidBecomeActiveNotification
        object:nil
        queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *notification) {
            PRSCreateCard();
            PRSUpdatePlayback();
        }];
}

__attribute__((constructor))
static void PRSConstructor(void) {
    NSLog(@"[Prismatic] Build 13 loaded");
    PRSInitialize();
}
