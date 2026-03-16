#import "DSGroupedTableViewController.h"
#import "DSMixiHelper.h"

@protocol MixiAdvancedOptionsDelegate;

@interface DSMixiAdvancedOptionsViewController : DSGroupedTableViewController {
    NSArray *availablePrivacySettings_;
    NSDictionary *privacySettingsMap_;
    id<MixiAdvancedOptionsDelegate> __unsafe_unretained delegate_;
    MixiPrivacySetting originalPrivacySetting_;
    DSBarButton *doneButton_;
}

@property (nonatomic,unsafe_unretained) id<MixiAdvancedOptionsDelegate> delegate;

@end

@protocol MixiAdvancedOptionsDelegate<NSObject>

@optional

- (void)mixiDidSelectPrivacySetting:(MixiPrivacySetting)privacySetting;
- (void)mixiDidCancelPrivacySetting;

@end

