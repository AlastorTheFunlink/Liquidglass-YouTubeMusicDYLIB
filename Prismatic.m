
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

static NSInteger const PRSTestBoxTag = 827461;

static void PRSShowTestBox(void) {
    UIApplication *app = UIApplication.sharedApplication;

    UIWindow *window = nil;

    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in app.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;

            UIWindowScene *windowScene = (UIWindowScene *)scene;

            if (windowScene.activationState !=
                UISceneActivationStateForegroundActive) continue;

            for (UIWindow *candidate in windowScene.windows) {
                if (candidate.isKeyWindow) {
                    window = candidate;
                    break;
                }
            }

            if (window) break;
        }
    }

    if (!window) {
        NSLog(@"[Prismatic] No active window found");
        return;
    }

    if ([window viewWithTag:PRSTestBoxTag]) {
        NSLog(@"[Prismatic] Test box already exists");
        return;
    }

    UIView *box = [[UIView alloc] init];

    box.tag = PRSTestBoxTag;
    box.translatesAutoresizingMaskIntoConstraints = NO;
    box.backgroundColor = UIColor.whiteColor;
    box.layer.cornerRadius = 12;
    box.layer.borderWidth = 3;
    box.layer.borderColor = UIColor.blackColor.CGColor;
    box.userInteractionEnabled = NO;

    UILabel *label = [[UILabel alloc] init];
    label.text = @"PRISMATIC";
    label.textColor = UIColor.blackColor;
    label.font = [UIFont boldSystemFontOfSize:20];
    label.translatesAutoresizingMaskIntoConstraints = NO;

    [box addSubview:label];
    [window addSubview:box];

    [NSLayoutConstraint activateConstraints:@[
        [box.centerXAnchor constraintEqualToAnchor:window.centerXAnchor],
        [box.centerYAnchor constraintEqualToAnchor:window.centerYAnchor],
        [box.widthAnchor constraintEqualToConstant:180],
        [box.heightAnchor constraintEqualToConstant:120],

        [label.centerXAnchor constraintEqualToAnchor:box.centerXAnchor],
        [label.centerYAnchor constraintEqualToAnchor:box.centerYAnchor]
    ]];

    NSLog(@"[Prismatic] TEST BOX DISPLAYED");
}

__attribute__((constructor))
static void PRSInitialize(void) {
    NSLog(@"[Prismatic] Constructor executed");

    dispatch_async(dispatch_get_main_queue(), ^{
        PRSShowTestBox();
    });

    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidBecomeActiveNotification
        object:nil
        queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *notification) {
            PRSShowTestBox();
        }];
}
