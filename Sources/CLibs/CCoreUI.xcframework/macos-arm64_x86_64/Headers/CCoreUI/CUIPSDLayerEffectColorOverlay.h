#import <Foundation/Foundation.h>

#import "CUIPSDLayerEffectComponent.h"

@class CUIColor;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDLayerEffectColorOverlay : CUIPSDLayerEffectComponent

@property (strong, nullable) CUIColor *color;
@property double opacity;
@property int blendMode;

@end

NS_ASSUME_NONNULL_END
