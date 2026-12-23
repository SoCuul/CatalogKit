#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CUIColor : NSObject <NSCopying>

+ (instancetype)colorWithCGColor:(CGColorRef)color;

- (instancetype)initWithCGColor:(CGColorRef)color;

/// NULL after plain `-init`
@property (nonatomic, readonly, nullable) CGColorRef CGColor;

@end

NS_ASSUME_NONNULL_END
