#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>

#import "CoreUITypes.h"

@class CSIBitmapWrapper, CUIPSDGradient, CUIShapeEffectPreset, MDLAsset, MDLMesh, MDLSubmesh;

NS_ASSUME_NONNULL_BEGIN

@interface CSIGenerator : NSObject

+ (int)fileEncoding;
+ (void)setFileEncoding:(int)fileEncoding;

- (instancetype)initWithCanvasSize:(CGSize)canvasSize sliceCount:(unsigned int)sliceCount layout:(short)layout;
- (instancetype)initWithRawData:(NSData *)data pixelFormat:(unsigned int)pixelFormat layout:(short)layout;
- (instancetype)initWithInternalReferenceRect:(CGRect)rect layout:(short)layout;
/// Nil `assetPackIdentifier` for a tags-only reference
- (instancetype)initWithExternalReference:(nullable NSString *)assetPackIdentifier tags:(NSSet<NSString *> *)tags;
- (instancetype)initWithColorNamed:(nullable NSString *)name colorSpaceID:(unsigned long long)colorSpaceID components:(NSArray *)components;
- (instancetype)initWithColorNamed:(nullable NSString *)name
                      colorSpaceID:(unsigned long long)colorSpaceID
                        components:(NSArray *)components
       linkedToSystemColorWithName:(NSString *)systemColorName;
- (instancetype)initWithGradientNamed:(NSString *)name
                                 type:(long long)type
                           startPoint:(CGPoint)startPoint
                             endPoint:(CGPoint)endPoint
                           colorNames:(NSArray<NSString *> *)colorNames
                           colorStops:(NSArray<NSNumber *> *)colorStops API_AVAILABLE(macos(26.0));
- (instancetype)initWithShapeEffectPreset:(CUIShapeEffectPreset *)preset forScaleFactor:(unsigned int)scale;
- (instancetype)initWithLayerStackData:(nullable NSData *)data withCanvasSize:(CGSize)canvasSize;
- (instancetype)initWithLayerStackData:(nullable NSData *)data
                                  type:(long long)type
                        withCanvasSize:(CGSize)canvasSize API_AVAILABLE(macos(13.0));
- (instancetype)initWithMultisizeImageSetNamed:(NSString *)name sizesByIndex:(NSDictionary<NSNumber *, NSValue *> *)sizesByIndex;
- (instancetype)initWithNameList:(NSArray *)names;
- (instancetype)initWithTextStyleNamed:(NSString *)name
                              fontName:(NSString *)fontName
                              fontSize:(double)fontSize
                          maxPointSize:(double)maxPointSize
                          minPointSize:(double)minPointSize
                          scalingStyle:(short)scalingStyle
                             alignment:(short)alignment;
- (instancetype)initWithTextureForPixelFormat:(long long)pixelFormat;
- (instancetype)initWithTextureImageWithSize:(CGSize)size forPixelFormat:(long long)pixelFormat cubeMap:(BOOL)cubeMap;
- (instancetype)initWithModelAsset:(MDLAsset *)asset;
- (instancetype)initWithModelMesh:(MDLMesh *)mesh;
- (instancetype)initWithModelSubmesh:(MDLSubmesh *)submesh;

- (NSData *)CSIRepresentationWithCompression:(BOOL)compression;

#pragma mark - Common

@property (nonatomic, copy, nullable) NSString *name;
@property (nonatomic, copy, nullable) NSString *utiType;
@property (nonatomic) CGSize size;
@property (nonatomic) unsigned int scaleFactor;
@property (nonatomic) CGSize physicalSizeInMeters;
@property (nonatomic) short colorSpaceID;
@property (nonatomic) unsigned int pixelFormat;
@property (nonatomic) int blendMode;
@property (nonatomic) double opacity;
@property (nonatomic) int exifOrientation;
@property (nonatomic) long long templateRenderingMode;
@property (nonatomic) BOOL isVectorBased;
@property (nonatomic) BOOL isTintable;
@property (nonatomic) BOOL isFlippable;
@property (nonatomic) BOOL preservedVectorRepresentation;
@property (nonatomic) BOOL preserveForArchiveOnly API_AVAILABLE(macos(13.0));
@property (nonatomic) BOOL optOutOfThinning;
@property (nonatomic, getter=isExcludedFromContrastFilter) BOOL excludedFromContrastFilter;
@property (nonatomic, copy) NSDate *modtime;
@property (nonatomic, copy, nullable) NSDictionary *renditionProperties;
@property long long targetPlatform;

#pragma mark - Compression

@property long long compressionType;
@property (nonatomic) double compressionQuality;
@property (nonatomic) BOOL allowsPaletteImageCompression;
@property (nonatomic) BOOL allowsDeepmapImageCompression;
@property (nonatomic) BOOL allowsDeepmap2ImageCompression;
@property (nonatomic) BOOL allowsHevcCompression;
@property (nonatomic) BOOL allowsMultiPassEncoding;
@property (nonatomic) BOOL allowsOptimalRowbytesPacking;

#pragma mark - Bitmaps and Geometry

- (void)addBitmap:(CSIBitmapWrapper *)bitmap;
- (void)addSliceRect:(CGRect)rect;
// Pinned: the importer would otherwise name it `add(_:)`
- (void)addMetrics:(_csiSlicingMetrics)metrics NS_SWIFT_NAME(addMetrics(_:));
@property (nonatomic) CGRect alphaCroppedFrame;
@property (nonatomic) CGSize originalUncroppedSize;

@property (nonatomic, readonly) NSArray *layerReferences;
- (void)addLayerReference:(id)layerReference;

- (nullable id)rawData;

#pragma mark - Gradients, Effects and Colors

@property (nonatomic, strong, nullable) CUIPSDGradient *gradient;
@property (nonatomic, strong, nullable) CUIShapeEffectPreset *effectPreset;
@property (nonatomic, copy, nullable) NSArray *colorComponents;

#pragma mark - Text Styles

@property (nonatomic, copy, nullable) NSString *fontName;
@property (nonatomic) double fontSize;
@property (nonatomic) double maxPointSize;
@property (nonatomic) double minPointSize;
@property (nonatomic) short scalingStyle;
@property (nonatomic) short alignment;

#pragma mark - Multisize Image Sets

@property (nonatomic, copy, nullable) NSDictionary<NSNumber *, NSValue *> *sizesByIndex;
@property (nonatomic) BOOL clampMetrics;

#pragma mark - Vector Glyphs

@property (nonatomic) unsigned int standardVectorSize;
@property (nonatomic, copy, nullable) NSArray *vectorSizes;
@property (nonatomic) float baseline;
@property (nonatomic) float capHeight;
@property (nonatomic) _cuiEdgeInsets alignmentRectInsets;
@property (nonatomic) float templateVersion;
@property (nonatomic, getter=isInterpolatable) BOOL interpolatable;
@property (nonatomic) long long vectorGlyphRenderingMode API_AVAILABLE(macos(13.0));
@property (nonatomic) BOOL vectorContainsMulticolorLayers API_AVAILABLE(macos(13.0));
@property (nonatomic) BOOL vectorContainsHierarchicalLayers API_AVAILABLE(macos(13.0));

#pragma mark - Textures

@property (nonatomic) long long textureFormat;
@property (nonatomic) long long textureInterpretation;
@property (nonatomic) BOOL cubemap;
@property (nonatomic) BOOL textureOpaque;
@property (nonatomic, readonly) NSArray *mipReferences;
- (void)addMipReference:(id)mipReference;

#pragma mark - Models

@property (nonatomic, copy, nullable) MDLAsset *modelAsset;
@property (nonatomic, copy, nullable) MDLMesh *modelMesh;
@property (nonatomic, copy, nullable) MDLSubmesh *modelSubmesh;
@property (nonatomic, readonly) NSArray *meshReferences;
@property (nonatomic, readonly) NSArray *submeshReferences;
@property (nonatomic) simd_float4x4 transformation;
@property (nonatomic) int objectVersion;
- (void)addMeshReference:(id)meshReference;
- (void)addSubmeshReference:(id)submeshReference;

@end

NS_ASSUME_NONNULL_END
