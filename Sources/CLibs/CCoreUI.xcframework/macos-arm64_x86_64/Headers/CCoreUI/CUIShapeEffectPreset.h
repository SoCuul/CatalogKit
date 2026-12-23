#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

@class CUIPSDLayerEffects;

NS_ASSUME_NONNULL_BEGIN

@interface CUIShapeEffectPreset : NSObject

+ (nullable NSArray *)requiredEffectParametersForEffectType:(unsigned int)effectType;

- (instancetype)initWithEffectScale:(double)scale;

@property float minimumShadowSpread;

- (double)effectScale;
- (unsigned long long)effectCount;
- (unsigned int)effectTypeAtIndex:(unsigned long long)index;
- (_csiEffectValue)valueForParameter:(unsigned int)parameter inEffectAtIndex:(unsigned long long)index;
/// Goes into the last effect if its type matches `effectType`, else a new effect
- (void)appendValue:(_csiEffectValue)value forParameter:(unsigned int)parameter withEffectType:(unsigned int)effectType;

/// Omits effects that have no `CUIPSDLayerEffectComponent` subclass
- (CUIPSDLayerEffects *)layerEffectsRepresentation;

#pragma mark - Adding Effects

- (void)addColorFillWithRed:(unsigned int)red
                      green:(unsigned int)green
                       blue:(unsigned int)blue
                    opacity:(double)opacity
                  blendMode:(unsigned int)blendMode
                   tintable:(BOOL)tintable;
- (void)addGradientFillWithTopColorRed:(unsigned int)topRed
                                 green:(unsigned int)topGreen
                                  blue:(unsigned int)topBlue
                        bottomColorRed:(unsigned int)bottomRed
                                 green:(unsigned int)bottomGreen
                                  blue:(unsigned int)bottomBlue
                               opacity:(double)opacity
                             blendMode:(unsigned int)blendMode;
- (void)addInnerShadowWithColorRed:(unsigned int)red
                             green:(unsigned int)green
                              blue:(unsigned int)blue
                           opacity:(double)opacity
                              blur:(int)blur
                            offset:(int)offset
                             angle:(int)angle
                         blendMode:(unsigned int)blendMode;
- (void)addInnerGlowWithColorRed:(unsigned int)red
                           green:(unsigned int)green
                            blue:(unsigned int)blue
                         opacity:(double)opacity
                            blur:(int)blur
                       blendMode:(unsigned int)blendMode;
- (void)addBevelEmbossWithHighlightColorRed:(unsigned int)highlightRed
                                      green:(unsigned int)highlightGreen
                                       blue:(unsigned int)highlightBlue
                                    opacity:(double)highlightOpacity
                             shadowColorRed:(unsigned int)shadowRed
                                      green:(unsigned int)shadowGreen
                                       blue:(unsigned int)shadowBlue
                                    opacity:(double)shadowOpacity
                                       blur:(int)blur
                                     soften:(int)soften
                                 bevelStyle:(unsigned int)bevelStyle;

- (void)addShapeOpacityWithOpacity:(double)opacity;
- (void)addOutputOpacityWithOpacity:(double)opacity;
- (void)addHueSaturationWithColorRed:(unsigned int)red
                               green:(unsigned int)green
                                blue:(unsigned int)blue
                               angle:(int)angle
                               width:(int)width
                            tintable:(BOOL)tintable;
- (void)addExtraShadowWithColorRed:(unsigned int)red
                             green:(unsigned int)green
                              blue:(unsigned int)blue
                           opacity:(double)opacity
                              blur:(int)blur
                            spread:(int)spread
                            offset:(int)offset
                             angle:(int)angle;

@end

NS_ASSUME_NONNULL_END
