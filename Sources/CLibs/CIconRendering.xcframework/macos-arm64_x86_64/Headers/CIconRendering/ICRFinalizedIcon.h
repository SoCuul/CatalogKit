#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

#import "ICRGlobalConfiguration.h"
#import "ICRTypes.h"

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface ICRFinalizedIcon : NSObject

@property (nonatomic, readonly) unsigned long long layoutDirection;

- (nullable instancetype)initFromSerializedData:(NSData *)data
                                         device:(nullable id)device
                                          error:(NSError *_Nullable *_Nullable)error;

- (nullable NSData *)serializedDataWithError:(NSError *_Nullable *_Nullable)error;

- (nullable CGImageRef)renderedIconWithConfiguration:(ICRGlobalConfiguration *)configuration;
/// No chiclet mask: the artwork drawn out to the whole canvas
- (nullable CGImageRef)renderedFullBleedIconWithConfiguration:(ICRGlobalConfiguration *)configuration;
- (nullable CGImageRef)renderedFullBleedIconWithConfiguration:(ICRGlobalConfiguration *)configuration
                             excludeChicletSpecularHighlights:(BOOL)excludeChicletSpecularHighlights;
/// The flattened form, for use on older systems
- (nullable CGImageRef)renderedLegacyCompatibleIconWithConfiguration:(ICRGlobalConfiguration *)configuration
                                                      forDeviceClass:(ICRIconDeviceClass)deviceClass
                                                     maskToIconShape:(BOOL)maskToIconShape;
/// The artwork alone, for a host that draws the glass chiclet itself
- (nullable CGImageRef)renderedSystemGlassCompatibleIconWithConfiguration:(ICRGlobalConfiguration *)configuration;

@end

NS_ASSUME_NONNULL_END
