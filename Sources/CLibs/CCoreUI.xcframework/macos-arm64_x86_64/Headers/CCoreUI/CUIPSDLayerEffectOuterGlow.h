#import <Foundation/Foundation.h>

#import "CUIPSDLayerEffectComponent.h"

@class CUIColor;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDLayerEffectOuterGlow : CUIPSDLayerEffectComponent

@property (strong, nullable) CUIColor *color;
@property double opacity;
@property int blendMode;
@property unsigned long long blurSize;
@property unsigned long long spread;

@end

NS_ASSUME_NONNULL_END
