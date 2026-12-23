#import <Foundation/Foundation.h>

@class CUIPSDGradientEvaluator;

NS_ASSUME_NONNULL_BEGIN

@interface CUIPSDGradient : NSObject

/// Lossy: drops opacity stops, fill color, dither and smoothing
+ (nullable instancetype)cuiPSDGradientWithColors:(NSArray *)colors
                                        locations:(NSArray *)locations
                                midpointLocations:(NSArray *)midpointLocations
                                            angle:(double)angle
                                            style:(unsigned int)style;

- (instancetype)initWithEvaluator:(CUIPSDGradientEvaluator *)evaluator
                     drawingAngle:(double)drawingAngle
                    gradientStyle:(unsigned int)gradientStyle;

@property (nonatomic, strong) CUIPSDGradientEvaluator *evaluator;
@property (nonatomic) double drawingAngle;
@property (nonatomic) unsigned int gradientStyle;

@end

NS_ASSUME_NONNULL_END
