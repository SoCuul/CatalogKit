#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedImage.h"

@class CUINamedGradient;

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedLayerImage : CUINamedImage

@property (nonatomic) CGRect frame;
@property (nonatomic) BOOL fixedFrame;
@property (nonatomic) double opacity;
@property (nonatomic) int blendMode;

@property (nonatomic) double blurStrength API_AVAILABLE(macos(26.0));
@property (nonatomic) BOOL hasLightingEffects API_AVAILABLE(macos(26.0));
@property (nonatomic, copy, nullable) NSString *gradientOrColorName API_AVAILABLE(macos(26.0));
@property (nonatomic, readonly, nullable) CGColorRef color API_AVAILABLE(macos(26.0));
@property (nonatomic, readonly, nullable) CUINamedGradient *gradient API_AVAILABLE(macos(26.0));

@end

NS_ASSUME_NONNULL_END
