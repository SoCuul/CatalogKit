#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedColor : CUINamedLookup

/// A malformed color reads as black
@property (nonatomic, readonly, nullable) CGColorRef cgColor;
@property (nonatomic, readonly, nullable) NSString *systemColorName;
@property (nonatomic, readonly) BOOL substituteWithSystemColor;

@end

NS_ASSUME_NONNULL_END
