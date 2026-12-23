#import <Foundation/Foundation.h>

#import "CoreUITypes.h"
#import "CUIPSDGradientStop.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDGradientColorStop : CUIPSDGradientStop <NSCoding>

+ (instancetype)colorStopWithLocation:(double)location gradientColor:(_psdGradientColor)color;

- (instancetype)initWithLocation:(double)location gradientColor:(_psdGradientColor)color;

@property (nonatomic, readonly) double colorLocation;
@property (nonatomic, readonly) _psdGradientColor gradientColor;

@end

NS_ASSUME_NONNULL_END
