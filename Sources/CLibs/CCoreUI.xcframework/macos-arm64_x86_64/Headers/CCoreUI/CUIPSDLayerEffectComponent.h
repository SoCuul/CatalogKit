#import <Foundation/Foundation.h>

@class CUIShapeEffectPreset;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDLayerEffectComponent : NSObject

/// Fails on the base class, only subclasses decode.
- (nullable instancetype)initWithEffectFromPreset:(CUIShapeEffectPreset *)preset atIndex:(unsigned int)index;

@property (strong, nullable) NSString *name;
@property BOOL visible;

- (unsigned int)effectType;

- (BOOL)updateLayerEffectPreset:(CUIShapeEffectPreset *)preset error:(NSError *_Nullable *_Nullable)error;

@end

NS_ASSUME_NONNULL_END
