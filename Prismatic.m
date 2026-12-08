#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

static void PRSApplyLiquidGlassAppearance(void) {
    if (@available(iOS 13.0, *)) {
        // Navigation bars: transparent material with a soft system blur.
        UINavigationBarAppearance *navigationAppearance =
            [[UINavigationBarAppearance alloc] init];
        [navigationAppearance configureWithTransparentBackground];
        navigationAppearance.backgroundEffect =
            [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
        navigationAppearance.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.035];
        navigationAppearance.shadowColor = UIColor.clearColor;

        UINavigationBar *navigationBars = UINavigationBar.appearance;
        navigationBars.standardAppearance = navigationAppearance;
        navigationBars.scrollEdgeAppearance = navigationAppearance;
        navigationBars.compactAppearance = navigationAppearance;
        if (@available(iOS 15.0, *)) {
            navigationBars.compactScrollEdgeAppearance = navigationAppearance;
        }

        // Tab bars: the same restrained glass treatment.
        UITabBarAppearance *tabAppearance = [[UITabBarAppearance alloc] init];
        [tabAppearance configureWithTransparentBackground];
        tabAppearance.backgroundEffect =
            [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
        tabAppearance.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.035];
        tabAppearance.shadowColor = UIColor.clearColor;

        UITabBar *tabBars = UITabBar.appearance;
        tabBars.standardAppearance = tabAppearance;
        if (@available(iOS 15.0, *)) {
            tabBars.scrollEdgeAppearance = tabAppearance;
        }

        // Search bars get a subtle translucent background, without changing layout.
        UISearchBar *searchBars = UISearchBar.appearance;
        searchBars.translucent = YES;
    }
}

__attribute__((constructor))
static void PRSInitialize(void) {
    @autoreleasepool {
        dispatch_async(dispatch_get_main_queue(), ^{
            PRSApplyLiquidGlassAppearance();
        });
    }
}
