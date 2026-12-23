#import <Foundation/Foundation.h>

@class CUIPSDLayerEffectComponent;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDLayerEffects : NSObject

@property (strong) NSDictionary *effectList;
@property double effectScale;
@property BOOL visible;

- (void)addLayerEffectComponent:(CUIPSDLayerEffectComponent *)component;

@end

NS_ASSUME_NONNULL_END
