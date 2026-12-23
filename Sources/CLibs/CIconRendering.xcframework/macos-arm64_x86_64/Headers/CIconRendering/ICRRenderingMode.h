#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface ICRRenderingMode : NSObject

@property (class, readonly) ICRRenderingMode *color;
@property (class, readonly) ICRRenderingMode *clear;

+ (ICRRenderingMode *)tintWithRed:(double)red green:(double)green blue:(double)blue alpha:(double)alpha;

@end

NS_ASSUME_NONNULL_END
