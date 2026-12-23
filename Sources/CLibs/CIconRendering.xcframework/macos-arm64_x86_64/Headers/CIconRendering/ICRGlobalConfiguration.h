#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@import CCoreUI;

#import "ICRTypes.h"

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.0))
@interface ICRGlobalConfiguration : NSObject

@property (nonatomic) double lightAngle;
@property (nonatomic) ICRUnitSphericalCoordinates lightAngles;
@property (nonatomic) ICRUnitCartesianCoordinates lightDirection;
@property (nonatomic) double lightIntensity;

@property (nonatomic) BOOL effectsAreEnabled;
@property (nonatomic) CGSize canvasSize API_AVAILABLE(macos(27.0));

@property (nonatomic, strong, nullable) NSNumber *allowHDR API_AVAILABLE(macos(27.0));
@property (nonatomic, strong, nullable) NSNumber *relativeIconInset;
@property (nonatomic, strong, nullable) NSNumber *chicletDropShadow;

@property (nonatomic, strong, nullable) CUIEncapsulationShape *encapsulationShape;

@end

NS_ASSUME_NONNULL_END
