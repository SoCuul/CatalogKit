#import <Foundation/Foundation.h>

#import "CoreUITypes.h"
#import "CUIPSDGradientColorStop.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDGradientDoubleColorStop : CUIPSDGradientColorStop <NSCoding>

+ (instancetype)doubleColorStopWithLocation:(double)location
                                leadInColor:(_psdGradientColor)leadInColor
                               leadOutColor:(_psdGradientColor)leadOutColor;

- (instancetype)initWithLocation:(double)location
                     leadInColor:(_psdGradientColor)leadInColor
                    leadOutColor:(_psdGradientColor)leadOutColor;

@property (nonatomic, readonly) _psdGradientColor leadInColor;
@property (nonatomic, readonly) _psdGradientColor leadOutColor;

@end

NS_ASSUME_NONNULL_END
