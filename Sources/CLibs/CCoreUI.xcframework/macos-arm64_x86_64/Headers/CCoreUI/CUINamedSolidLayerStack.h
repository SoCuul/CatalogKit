#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(13.0))
@interface CUINamedSolidLayerStack : CUINamedLookup

@property (nonatomic, strong, nullable) NSArray *layers;
@property (nonatomic, readonly) CGSize size;
@property (nonatomic, readonly, nullable) CGImageRef flattenedImage;

- (nullable id)layerImageAtIndex:(unsigned long long)index;

@end

NS_ASSUME_NONNULL_END
