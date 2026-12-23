#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedVectorImage : CUINamedLookup

@property (nonatomic, readonly) double scale;
@property (nonatomic, readonly, nullable) CGPDFDocumentRef pdfDocument;

- (nullable CGImageRef)rasterizeImageUsingScaleFactor:(double)scale forTargetSize:(CGSize)size;

@end

NS_ASSUME_NONNULL_END
