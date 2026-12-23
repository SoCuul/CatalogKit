#import <Foundation/Foundation.h>

#import "CUIPSDLayerEffectComponent.h"

@class CUIColor;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDLayerEffectBevelEmboss : CUIPSDLayerEffectComponent

@property unsigned long long blurSize;
@property unsigned long long softenSize;
@property unsigned int direction;
@property short angle;
@property unsigned long long altitude;

@property (strong, nullable) CUIColor *highlightColor;
@property double highlightOpacity;
@property int highlightBlendMode;

@property (strong, nullable) CUIColor *shadowColor;
@property double shadowOpacity;
@property int shadowBlendMode;

@end

NS_ASSUME_NONNULL_END
