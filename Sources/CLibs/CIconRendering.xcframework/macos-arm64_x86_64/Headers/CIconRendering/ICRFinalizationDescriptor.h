#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "ICRRenderingMode.h"
#import "ICRTypes.h"

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(27.0))
@interface ICRFinalizationDescriptor : NSObject

@property (nonatomic) CGSize size;
@property (nonatomic) long long scale;

@property (nonatomic) ICRIconDeviceClass deviceClass;
@property (nonatomic) ICRAppearance appearance;
@property (nonatomic, strong) ICRRenderingMode *renderingMode;
@property (nonatomic) unsigned long long layoutDirection;
@property (nonatomic) ICRDesignGeneration designGeneration;
@property (nonatomic) BOOL forceClearBackground;
/// Nil draws as a boxed YES does. Only a boxed NO moves the geometry.
@property (nonatomic, strong, nullable) NSNumber *useLegacyInsetting;

- (instancetype)initWithSize:(CGSize)size
                       scale:(long long)scale
                 deviceClass:(ICRIconDeviceClass)deviceClass
                  appearance:(ICRAppearance)appearance
               renderingMode:(ICRRenderingMode *)renderingMode;

@end

NS_ASSUME_NONNULL_END
