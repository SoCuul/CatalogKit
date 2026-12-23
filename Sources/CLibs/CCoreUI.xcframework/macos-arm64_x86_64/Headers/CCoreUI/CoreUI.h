#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CoreUI : NSObject

+ (long long)coreUICompatibleMode;
+ (void)_determineCompatibilityMode;

@end

NS_ASSUME_NONNULL_END
