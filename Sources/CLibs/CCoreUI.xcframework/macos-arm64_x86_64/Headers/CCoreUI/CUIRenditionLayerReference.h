#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

@class CUIRenditionKey;

NS_ASSUME_NONNULL_BEGIN

@interface CUIRenditionLayerReference : NSObject

@property (nonatomic) CGRect frame;
@property (nonatomic, copy, nullable) NSString *layerName;
@property (nonatomic) double opacity;
@property (nonatomic) int blendMode;
@property (nonatomic, strong, nullable) CUIRenditionKey *referenceKey;
@property (nonatomic) BOOL fixedFrame;
@property (nonatomic) BOOL makeOpaqueIfPossible;

// Glass material (26+): zero outside layered icons
@property (nonatomic) float blurStrength API_AVAILABLE(macos(26.0));
@property (nonatomic, copy, nullable) NSString *gradientOrColorName API_AVAILABLE(macos(26.0));
@property (nonatomic, copy, nullable) NSString *colorName API_AVAILABLE(macos(26.0));
@property (nonatomic) BOOL hasLightingEffects API_AVAILABLE(macos(26.0));
@property (nonatomic) BOOL hasSpecular API_AVAILABLE(macos(26.0));
@property (nonatomic) BOOL gathersSpecularByElement API_AVAILABLE(macos(26.0));
@property (nonatomic) long long shadowStyle API_AVAILABLE(macos(26.0));
@property (nonatomic) double shadowOpacity API_AVAILABLE(macos(26.0));
@property (nonatomic) double translucency API_AVAILABLE(macos(26.0));

// Glass material (27+)
@property (nonatomic) double refractionStrength API_AVAILABLE(macos(27.0));
@property (nonatomic) double refractionHeight API_AVAILABLE(macos(27.0));
@property (nonatomic) long long specularPlacement API_AVAILABLE(macos(27.0));

@end

NS_ASSUME_NONNULL_END
