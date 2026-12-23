#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@class CUIShapeEffectPreset;

NS_ASSUME_NONNULL_BEGIN

@interface CUIShapeEffectStack : NSObject

- (instancetype)initWithEffectPreset:(CUIShapeEffectPreset *)preset;

@property (nonatomic, readonly) BOOL hasEffects;

/// `scale` only moves padding
- (nullable CGImageRef)newFlattenedImageFromShapeCGImage:(CGImageRef)shape withScale:(double)scale CF_RETURNS_RETAINED;

/// Absolute, not a multiplier
- (void)scaleEffectParametersBy:(double)scale;

@end

NS_ASSUME_NONNULL_END
