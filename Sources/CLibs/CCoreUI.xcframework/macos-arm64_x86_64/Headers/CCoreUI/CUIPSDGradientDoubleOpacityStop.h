#import <Foundation/Foundation.h>

#import "CUIPSDGradientOpacityStop.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDGradientDoubleOpacityStop : CUIPSDGradientOpacityStop <NSCoding>

+ (instancetype)doubleOpacityStopWithLocation:(double)location
                                leadInOpacity:(double)leadInOpacity
                               leadOutOpacity:(double)leadOutOpacity;

- (instancetype)initWithLocation:(double)location
                   leadInOpacity:(double)leadInOpacity
                  leadOutOpacity:(double)leadOutOpacity;

@property (nonatomic, readonly) double leadInOpacity;
@property (nonatomic, readonly) double leadOutOpacity;

@end

NS_ASSUME_NONNULL_END
