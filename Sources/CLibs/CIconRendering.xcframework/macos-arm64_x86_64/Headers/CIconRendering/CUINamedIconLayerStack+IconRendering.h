#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@import CCoreUI;

#import "ICRFinalizationDescriptor.h"
#import "ICRFinalizedIcon.h"
#import "ICRRenderingMode.h"

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface CUINamedIconLayerStack (IconRendering)

- (nullable ICRFinalizedIcon *)finalizedIconWithSize:(CGSize)size
                                               scale:(long long)scale
                                         deviceClass:(long long)deviceClass
                                          appearance:(unsigned long long)appearance
                                       renderingMode:(nullable ICRRenderingMode *)renderingMode;

- (nullable ICRFinalizedIcon *)finalizedIconWithDescriptor:(ICRFinalizationDescriptor *)descriptor
                                                     error:(NSError *_Nullable *_Nullable)error API_AVAILABLE(macos(27.0));

@end

NS_ASSUME_NONNULL_END
