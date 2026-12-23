#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Shared Metal icon texture cache
API_AVAILABLE(macos(26.0))
@interface ICRTexturePool : NSObject

+ (void)setCapacityBytes:(long long)capacityBytes;
+ (void)clear;

@end

NS_ASSUME_NONNULL_END
