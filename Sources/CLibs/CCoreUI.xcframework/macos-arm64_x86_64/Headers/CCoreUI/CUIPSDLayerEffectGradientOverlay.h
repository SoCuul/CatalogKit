#import <Foundation/Foundation.h>

#import "CUIPSDLayerEffectComponent.h"

@class CUIPSDGradient;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDLayerEffectGradientOverlay : CUIPSDLayerEffectComponent

@property (strong, nullable) CUIPSDGradient *gradient;

@end

NS_ASSUME_NONNULL_END
