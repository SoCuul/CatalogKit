#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

@class CUINamedGradient;

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface CUINamedIconLayerGroup : CUINamedLookup

@property (nonatomic, strong, nullable) NSArray *layers;
@property (nonatomic) double opacity;
@property (nonatomic) int blendMode;

@property (nonatomic) double blurStrength;
@property (nonatomic) double translucency;
@property (nonatomic) BOOL hasLightingEffects;
@property (nonatomic) BOOL hasSpecular;
@property (nonatomic) BOOL gathersSpecularByElement;
@property (nonatomic) long long shadowStyle;
@property (nonatomic) double shadowOpacity;
@property (nonatomic) double refractionStrength API_AVAILABLE(macos(27.0));
@property (nonatomic) double refractionHeight API_AVAILABLE(macos(27.0));
@property (nonatomic) long long specularPlacement API_AVAILABLE(macos(27.0));

@property (nonatomic, copy, nullable) NSString *gradientOrColorName;
@property (nonatomic, readonly, nullable) CGColorRef color;
@property (nonatomic, readonly, nullable) CUINamedGradient *gradient;

@end

NS_ASSUME_NONNULL_END
