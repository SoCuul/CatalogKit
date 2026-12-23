#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUIThemeRendition.h"

NS_ASSUME_NONNULL_BEGIN

/// Implemented only by `_CUIThemeNamedColorGradientRendition`
API_AVAILABLE(macos(26.0))
@interface CUIThemeRendition (NamedColorGradient)

@property (nonatomic, readonly) long long gradientType;
@property (nonatomic, readonly) CGPoint gradientStartPoint;
@property (nonatomic, readonly) CGPoint gradientEndPoint;
@property (nonatomic, readonly) NSArray *colorNames;
@property (nonatomic, readonly) NSArray<NSNumber *> *colorStops;

@end

NS_ASSUME_NONNULL_END
