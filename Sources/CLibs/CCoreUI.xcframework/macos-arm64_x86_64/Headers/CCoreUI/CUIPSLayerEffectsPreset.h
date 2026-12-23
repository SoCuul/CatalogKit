#import <Foundation/Foundation.h>

#import "CUIShapeEffectPreset.h"

@class CUIPSDLayerEffects;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSLayerEffectsPreset : CUIShapeEffectPreset

/// Drops `visible = NO` components. Fails for nil `effects` or a non-positive scale.
- (nullable instancetype)initWithLayerEffects:(CUIPSDLayerEffects *)effects forScaleFactor:(double)scale;

@end

NS_ASSUME_NONNULL_END
