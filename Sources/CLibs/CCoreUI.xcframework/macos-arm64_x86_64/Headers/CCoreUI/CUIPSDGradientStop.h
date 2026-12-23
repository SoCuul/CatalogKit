#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Midpoint stop. Subclasses are the color and opacity stops.
@interface CUIPSDGradientStop : NSObject <NSCoding, NSCopying>

- (instancetype)initWithLocation:(double)location;

@property (nonatomic) double location;

- (BOOL)isColorStop;
- (BOOL)isOpacityStop;
- (BOOL)isDoubleStop;

@end

NS_ASSUME_NONNULL_END
