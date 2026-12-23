#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUIThemeRendition.h"

NS_ASSUME_NONNULL_BEGIN

/// Implemented only by `_CUIThemeSVGRendition` and `_CUIThemeVectorGlyphRendition`
@interface CUIThemeRendition (SVG)

- (CGSize)canvasSize;

/// Read before `svgDocument`, whose parse frees the backing store
- (nullable NSData *)rawData;

- (short)containsMulticolorLayers API_AVAILABLE(macos(13.0));
- (short)containsHierarchicalLayers API_AVAILABLE(macos(13.0));

@end

NS_ASSUME_NONNULL_END
