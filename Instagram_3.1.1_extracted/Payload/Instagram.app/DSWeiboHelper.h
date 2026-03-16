
#import "DSServiceHelperProtocol.h"
#import "DSWeiboAuthViewController.h"

@interface DSWeiboHelper : NSObject<WeiboAuthDelegate, DSServiceHelperProtocol> {
    NSString *accessToken_;
}

@property (unsafe_unretained, nonatomic, readonly) NSString *accessToken;
@property (unsafe_unretained, nonatomic, readonly) NSString *serviceName;
@property (unsafe_unretained, nonatomic, readonly) NSString *shortServiceName;

+ (DSWeiboHelper *)sharedHelper;

- (NSString *)clientID;
- (NSString *)callbackURLString;
- (NSString *)authURLString;

@end
