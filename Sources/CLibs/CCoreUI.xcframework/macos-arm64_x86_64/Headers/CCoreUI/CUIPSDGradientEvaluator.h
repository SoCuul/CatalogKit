#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDGradientEvaluator : NSObject <NSCoding, NSCopying>

- (instancetype)initWithColorStops:(NSArray *)colorStops
                    colorMidpoints:(NSArray *)colorMidpoints
                      opacityStops:(NSArray *)opacityStops
                  opacityMidpoints:(NSArray *)opacityMidpoints
              smoothingCoefficient:(double)smoothingCoefficient
                         fillColor:(_psdGradientColor)fillColor
                            dither:(BOOL)dither;

@property (nonatomic) int blendMode;

- (NSArray *)colorStops;
- (NSArray *)colorMidpointLocations;
- (NSArray *)opacityStops;
- (NSArray *)opacityMidpointLocations;
- (double)smoothingCoefficient;
- (_psdGradientColor)fillColor;
- (double)fillCoefficient;
- (void)setFillCoefficient:(double)fillCoefficient;
- (BOOL)isDithered;

@end

NS_ASSUME_NONNULL_END
