#import <Foundation/Foundation.h>

#import "CUIThemeGradientDrawing.h"

@class CUIColor;

NS_ASSUME_NONNULL_BEGIN

@interface CUIThemeGradient : NSObject <CUIThemeGradientDrawing>

@property (nonatomic, readonly) int blendMode;
@property (nonatomic, readonly) CUIColor *fillColor;
@property (nonatomic, readonly) BOOL isDithered;
@property (nonatomic, readonly) double smoothingCoefficient;

- (NSArray<CUIColor *> *)colorStops;
- (NSArray *)colorLocations;
- (NSArray *)opacityStops;
- (NSArray *)opacityLocations;

@end

NS_ASSUME_NONNULL_END
