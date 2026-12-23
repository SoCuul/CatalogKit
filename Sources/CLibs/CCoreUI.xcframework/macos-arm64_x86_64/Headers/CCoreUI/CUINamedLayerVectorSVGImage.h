#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedVectorSVGImage.h"

@class CUINamedGradient;

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface CUINamedLayerVectorSVGImage : CUINamedVectorSVGImage

@property (nonatomic) CGRect frame;
@property (nonatomic) double opacity;
@property (nonatomic) int blendMode;
@property (nonatomic) double blurStrength;
@property (nonatomic) BOOL hasLightingEffects;
@property (nonatomic, copy, nullable) NSString *gradientOrColorName;
@property (nonatomic, readonly, nullable) CGColorRef color;
@property (nonatomic, readonly, nullable) CUINamedGradient *gradient;

@end

NS_ASSUME_NONNULL_END
