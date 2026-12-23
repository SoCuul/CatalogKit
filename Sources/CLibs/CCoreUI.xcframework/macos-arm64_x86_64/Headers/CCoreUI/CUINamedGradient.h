#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

@class CUICatalog;

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface CUINamedGradient : CUINamedLookup

@property (nonatomic, readonly) long long gradientType;
@property (nonatomic, readonly) CGPoint gradientStartPoint;
@property (nonatomic, readonly) CGPoint gradientEndPoint;
@property (nonatomic, readonly) NSArray<NSNumber *> *colorStops;
/// Array of `CGColorRef`
@property (nonatomic, readonly, nullable) NSArray *colors;

- (BOOL)_updateFromCatalog:(CUICatalog *)catalog
              displayGamut:(long long)displayGamut
               deviceIdiom:(long long)idiom
            appearanceName:(nullable NSString *)appearanceName;

@end

NS_ASSUME_NONNULL_END
