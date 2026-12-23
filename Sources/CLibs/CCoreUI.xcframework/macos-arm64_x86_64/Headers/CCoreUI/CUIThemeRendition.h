#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>

#import "CoreUITypes.h"

@class CUIShapeEffectPreset, CUIThemeGradient;

struct CGSVGDocument;
struct _csitextstyle;

NS_ASSUME_NONNULL_BEGIN

@interface CUIThemeRendition : NSObject

+ (NSString *)displayNameForRenditionType:(long long)renditionType;
+ (nullable Class)renditionClassForRenditionType:(long long)renditionType andPixelFormat:(unsigned int)pixelFormat;

- (nullable instancetype)initWithCSIData:(NSData *)csiData
                                  forKey:(const struct _renditionkeytoken *)key __attribute__((availability(macos, obsoleted=14.0)));
- (nullable instancetype)initWithCSIData:(NSData *)csiData
                                  forKey:(const struct _renditionkeytoken *)key
                                 version:(unsigned int)version API_AVAILABLE(macos(14.0));

#pragma mark - Record

@property (nonatomic, readonly) NSData *srcData;
/// Source filename. Nil if built in memory
@property (nonatomic, strong, nullable) NSString *internalName;
@property (nonatomic) long long type;
@property (nonatomic) unsigned int subtype;
@property (nonatomic) unsigned int internalScale;
@property (nonatomic) long long internalTemplateRenderingMode;
@property (nonatomic) int blendMode;
@property (nonatomic) double opacity;
@property (nonatomic) int exifOrientation;

- (NSString *)name;
- (void)setName:(id)name;
- (const struct _renditionkeytoken *)key;
- (unsigned short)valueForTokenIdentifier:(unsigned short)identifier;
- (double)scale;
- (int)pixelFormat;
- (int)bitmapEncoding;
- (unsigned long long)colorSpaceID;
- (id)utiType;
- (id)properties;
- (CGSize)physicalSizeInMeters;
- (long long)templateRenderingMode;
- (BOOL)isOpaque;
- (BOOL)isVectorBased;
- (BOOL)isTintable;
- (BOOL)isFlippable;
- (BOOL)optOutOfThinning;
- (BOOL)preservedVectorRepresentation;
- (BOOL)preserveForArchiveOnly API_AVAILABLE(macos(13.0));

#pragma mark - Bitmaps

- (nullable CGImageRef)unslicedImage;
- (nullable CGImageRef)uncroppedImage;
- (CGSize)unslicedSize;
- (CGSize)originalUncroppedSize;
- (CGRect)alphaCroppedRect;
- (unsigned long long)sourceRowbytes;
- (nullable id)imageForSliceIndex:(long long)index;
- (nullable id)maskForSliceIndex:(long long)index;
- (nullable id)sliceInformation;
- (nullable id)metrics;
- (BOOL)isTiled;
- (BOOL)isScaled;
- (BOOL)edgesOnly;

#pragma mark - Other Kinds

- (nullable CGColorRef)cgColor;
- (nullable id)systemColorName;
- (BOOL)substituteWithSystemColor;

- (nullable CUIThemeGradient *)gradient;
- (double)gradientDrawingAngle;
- (unsigned int)gradientStyle;
- (nullable CUIShapeEffectPreset *)effectPreset;

- (nullable CGPDFDocumentRef)pdfDocument;
- (nullable CGImageRef)createImageFromPDFRenditionWithScale:(double)scale CF_RETURNS_RETAINED;
- (nullable struct CGSVGDocument *)svgDocument;

- (double)vectorGlyphReferencePointSize;
- (nullable id)vectorGlyphAvailableSizes;
- (double)vectorGlyphBaseline;
- (double)vectorGlyphCapLine;
- (_cuiEdgeInsets)vectorGlyphAlignmentRectInsets;
- (float)vectorGlyphTemplateVersion;
- (long long)vectorGlyphRenderingMode API_AVAILABLE(macos(13.0));
- (BOOL)isInterpolatable;

- (nullable id)layerReferences;
- (nullable id)sizeIndexes;
- (nullable id)contentNames;
- (nullable const struct _csitextstyle *)csiTextStyle;
- (nullable id)data;
- (nullable id)assetPackIdentifier;
- (nullable id)externalTags;
- (nullable id)textureImages;
- (nullable id)mipLevels;
- (nullable id)provideTextureInfo;
- (long long)textureIntepretation;
- (nullable id)modelAsset;
- (nullable id)modelMesh;
- (nullable id)modelSubmesh;
- (int)objectVersion;
- (simd_float4x4)transformation;

#pragma mark - Links

- (BOOL)isInternalLink;
- (nullable id)linkingToRendition;
- (CGRect)_destinationFrame;

#pragma mark - Private

- (nullable id)_sourceRendition;
- (void)_setStructuredThemeStore:(id)themeStore;
- (void)_initializeRenditionKey:(const struct _renditionkeytoken *)key;
- (void)_initializeTypeIdentifiersWithLayout:(unsigned short)layout;

@end

NS_ASSUME_NONNULL_END
