
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

static UIVisualEffect *PRSCreateGlassEffect(void) {
    if (@available(iOS 26.0, *)) {
        return [UIGlassEffect effectWithStyle:UIGlassEffectStyleRegular];
    }

    return [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
}

static void PRSApplyLiquidGlassAppearance(void) {
    if (@available(iOS 13.0, *)) {

        UIVisualEffect *glassEffect = PRSCreateGlassEffect();

        // Navigation bar appearance
        UINavigationBarAppearance *navigationAppearance =
            [[UINavigationBarAppearance alloc] init];

        [navigationAppearance configureWithTransparentBackground];
        navigationAppearance.backgroundEffect = glassEffect;
        navigationAppearance.backgroundColor = UIColor.clearColor;
        navigationAppearance.shadowColor = UIColor.clearColor;

        UINavigationBar *navigationBars = UINavigationBar.appearance;

        navigationBars.standardAppearance = navigationAppearance;
        navigationBars.scrollEdgeAppearance = navigationAppearance;
        navigationBars.compactAppearance = navigationAppearance;

        if (@available(iOS 15.0, *)) {
            navigationBars.compactScrollEdgeAppearance = navigationAppearance;
        }

        // Tab bar appearance
        UITabBarAppearance *tabAppearance =
            [[UITabBarAppearance alloc] init];

        [tabAppearance configureWithTransparentBackground];
        tabAppearance.backgroundEffect = glassEffect;
        tabAppearance.backgroundColor = UIColor.clearColor;
        tabAppearance.shadowColor = UIColor.clearColor;

        UITabBar *tabBars = UITabBar.appearance;

        tabBars.standardAppearance = tabAppearance;

        if (@available(iOS 15.0, *)) {
            tabBars.scrollEdgeAppearance = tabAppearance;
        }

        // Search bar appearance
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
