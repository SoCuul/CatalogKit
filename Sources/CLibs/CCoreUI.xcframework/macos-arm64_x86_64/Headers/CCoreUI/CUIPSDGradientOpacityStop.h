#import <Foundation/Foundation.h>

#import "CUIPSDGradientStop.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDGradientOpacityStop : CUIPSDGradientStop <NSCoding>

+ (instancetype)opacityStopWithLocation:(double)location opacity:(double)opacity;

- (instancetype)initWithLocation:(double)location opacity:(double)opacity;

@property (nonatomic, readonly) double opacity;
@property (nonatomic, readonly) double opacityLocation;

@end

NS_ASSUME_NONNULL_END
