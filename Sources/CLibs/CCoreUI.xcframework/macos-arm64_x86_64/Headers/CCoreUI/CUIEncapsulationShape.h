#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface CUIEncapsulationShape : NSObject <NSCopying>

/// Fraction of the canvas, not points (eg. 0.26)
@property (class, readonly) double defaultRoundedRectCornerRadius;

+ (instancetype)newRoundedRect;
+ (instancetype)newRoundedRectWithCornerRadius:(double)radius;
+ (instancetype)newCapsule;
+ (instancetype)newCircle;

@property (nonatomic, readonly) long long graphicVariantShape;

- (nullable CGPathRef)pathInRect:(CGRect)rect;
- (nullable CGPathRef)pathInRect:(CGRect)rect inset:(double)inset;

@end

NS_ASSUME_NONNULL_END
