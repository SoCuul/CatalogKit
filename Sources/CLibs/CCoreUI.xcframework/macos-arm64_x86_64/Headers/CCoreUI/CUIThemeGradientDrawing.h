#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@class CUIColor;

NS_ASSUME_NONNULL_BEGIN

@protocol CUIThemeGradientDrawing

- (void)drawInRect:(CGRect)rect angle:(double)angle;
- (nullable CUIColor *)interpolatedColorAtLocation:(double)location;

@end

NS_ASSUME_NONNULL_END
