
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static NSInteger const PRSCardTag = 827462;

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
        (__bridge id)[UIColor colorWithRed:0.12 green:0.08 blue:0.35 alpha:1].CGColor,
        (__bridge id)[UIColor colorWithRed:0.12 green:0.25 blue:0.55 alpha:1].CGColor,
        (__bridge id)[UIColor colorWithRed:0.05 green:0.48 blue:0.58 alpha:1].CGColor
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

            UIWindowScene *windowScene = (UIWindowScene *)scene;

            if (windowScene.activationState !=
                UISceneActivationStateForegroundActive) continue;

            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) return window;
            }
        }
    }

    return nil;
}

static void PRSShowAuroraCard(void) {
    UIWindow *window = PRSGetActiveWindow();

    if (!window) {
        NSLog(@"[Prismatic] No active window");
        return;
    }

    if ([window viewWithTag:PRSCardTag]) return;

    UIView *container = [[UIView alloc] init];
    container.tag = PRSCardTag;
    container.translatesAutoresizingMaskIntoConstraints = NO;
    container.backgroundColor = UIColor.clearColor;
    container.userInteractionEnabled = NO;

    container.layer.shadowColor = [UIColor cyanColor].CGColor;
    container.layer.shadowOpacity = 0.30;
    container.layer.shadowRadius = 18;
    container.layer.shadowOffset = CGSizeMake(0, 5);

    PRSGradientCard *card = [[PRSGradientCard alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.layer.borderWidth = 1;
    card.layer.borderColor =
        [UIColor colorWithWhite:1 alpha:0.22].CGColor;

    [container addSubview:card];
    [window addSubview:container];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"PRISMATIC";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont systemFontOfSize:17
                                   weight:UIFontWeightHeavy];
    title.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *subtitle = [[UILabel alloc] init];
    subtitle.text = @"A U R O R A   I N T E R F A C E";
    subtitle.textColor =
        [UIColor colorWithWhite:1 alpha:0.72];
    subtitle.font = [UIFont systemFontOfSize:9
                                      weight:UIFontWeightSemibold];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;

    UIView *dot = [[UIView alloc] init];
    dot.backgroundColor =
        [UIColor colorWithRed:0.35 green:0.95 blue:1 alpha:1];
    dot.layer.cornerRadius = 4;
    dot.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *textStack = [[UIStackView alloc]
        initWithArrangedSubviews:@[title, subtitle]];
    textStack.axis = UILayoutConstraintAxisVertical;
    textStack.spacing = 4;
    textStack.translatesAutoresizingMaskIntoConstraints = NO;

    [card addSubview:dot];
    [card addSubview:textStack];

    UIStackView *visualizer = [[UIStackView alloc] init];
    visualizer.axis = UILayoutConstraintAxisHorizontal;
    visualizer.alignment = UIStackViewAlignmentBottom;
    visualizer.distribution = UIStackViewDistributionEqualSpacing;
    visualizer.spacing = 3;
    visualizer.translatesAutoresizingMaskIntoConstraints = NO;

    NSArray *heights = @[@9, @19, @13, @24, @15, @8];

    for (NSNumber *height in heights) {
        UIView *bar = [[UIView alloc] init];
        bar.backgroundColor =
            [UIColor colorWithRed:0.55 green:0.92 blue:1 alpha:0.95];
        bar.layer.cornerRadius = 2;
        bar.translatesAutoresizingMaskIntoConstraints = NO;

        [visualizer addArrangedSubview:bar];

        [NSLayoutConstraint activateConstraints:@[
            [bar.widthAnchor constraintEqualToConstant:4],
            [bar.heightAnchor constraintEqualToConstant:height.doubleValue]
        ]];
    }

    [card addSubview:visualizer];

    [NSLayoutConstraint activateConstraints:@[
        [container.topAnchor constraintEqualToAnchor:
            window.safeAreaLayoutGuide.topAnchor constant:14],
        [container.centerXAnchor constraintEqualToAnchor:
            window.centerXAnchor],
        [container.widthAnchor constraintEqualToConstant:300],
        [container.heightAnchor constraintEqualToConstant:82],

        [card.topAnchor constraintEqualToAnchor:container.topAnchor],
        [card.bottomAnchor constraintEqualToAnchor:container.bottomAnchor],
        [card.leadingAnchor constraintEqualToAnchor:container.leadingAnchor],
        [card.trailingAnchor constraintEqualToAnchor:container.trailingAnchor],

        [dot.widthAnchor constraintEqualToConstant:8],
        [dot.heightAnchor constraintEqualToConstant:8],
        [dot.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [dot.topAnchor constraintEqualToAnchor:card.topAnchor constant:24],

        [textStack.leadingAnchor constraintEqualToAnchor:dot.trailingAnchor constant:9],
        [textStack.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],

        [visualizer.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [visualizer.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [visualizer.widthAnchor constraintEqualToConstant:39],
        [visualizer.heightAnchor constraintEqualToConstant:26]
    ]];

    NSLog(@"[Prismatic] Aurora interface displayed");
}

__attribute__((constructor))
static void PRSInitialize(void) {
    NSLog(@"[Prismatic] Build 12 loaded");

    dispatch_async(dispatch_get_main_queue(), ^{
        PRSShowAuroraCard();
    });

    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidBecomeActiveNotification
        object:nil
        queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *notification) {
            PRSShowAuroraCard();
        }];
}
