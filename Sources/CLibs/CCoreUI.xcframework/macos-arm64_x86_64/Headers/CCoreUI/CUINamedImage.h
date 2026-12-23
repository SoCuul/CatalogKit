#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CoreUITypes.h"
#import "CUINamedLookup.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedImage : CUINamedLookup

// Nil when unresolved or bitmap-less
@property (nonatomic, readonly, nullable) CGImageRef image;
@property (nonatomic, readonly, nullable) CGImageRef croppedImage;

@property (nonatomic, readonly) CGSize size;
@property (nonatomic, readonly) double scale;
@property (nonatomic, readonly) long long imageType;
@property (nonatomic, readonly) int blendMode;
@property (nonatomic, readonly) double opacity;
@property (nonatomic, readonly) int exifOrientation;
@property (nonatomic, readonly) long long templateRenderingMode;
@property (nonatomic, readonly) BOOL isTemplate;
@property (nonatomic, readonly) BOOL isVectorBased;
@property (nonatomic, readonly) BOOL isFlippable;
@property (nonatomic, readonly) BOOL isStructured;
@property (nonatomic, readonly) BOOL isAlphaCropped;
@property (nonatomic, readonly) BOOL preservedVectorRepresentation;

@property (nonatomic, readonly) long long resizingMode;
@property (nonatomic, readonly) BOOL hasSliceInformation;
@property (nonatomic, readonly) BOOL hasAlignmentInformation;
@property (nonatomic, readonly) _cuiEdgeInsets edgeInsets;
@property (nonatomic, readonly) _cuiEdgeInsets alignmentEdgeInsets;

- (CGRect)alphaCroppedRect;
- (CGSize)originalUncroppedSize;
- (long long)resizingModeWithSubtype:(long long)subtype;
- (double)positionOfSliceBoundary:(unsigned int)boundary;
- (CUIRenditionKey *)baseKey;

/// NULL unless a PDF rendition
- (nullable CGImageRef)createImageFromPDFRenditionWithScale:(double)scale CF_RETURNS_RETAINED;

@end

NS_ASSUME_NONNULL_END
