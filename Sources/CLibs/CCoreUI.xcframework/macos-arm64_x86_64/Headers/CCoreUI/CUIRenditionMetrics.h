#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CUIRenditionMetrics : NSObject <NSCopying>

- (CGSize)imageSize;
- (double)scale;
- (double)baseline;

- (CGSize)edgeBottomLeftMargin;
- (CGSize)edgeTopRightMargin;
- (CGSize)contentBottomLeftMargin;
- (CGSize)contentTopRightMargin;
- (CGSize)auxiliary1BottomLeftMargin;
- (CGSize)auxiliary1TopRightMargin;
- (CGSize)auxiliary2BottomLeftMargin;
- (CGSize)auxiliary2TopRightMargin;

- (CGRect)edgeRect;
- (CGRect)contentRect;
- (CGRect)insetRectWithMetrics:(CGRect)rect;
- (CGRect)insetContentRectWithMetrics:(CGRect)rect;

- (BOOL)scalesHorizontally;
- (BOOL)scalesVertically;
- (BOOL)hasAlignmentEdgeMargins;
- (BOOL)hasOpaqueContentBounds;

@end

NS_ASSUME_NONNULL_END
