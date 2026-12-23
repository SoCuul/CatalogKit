#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CSIBitmapWrapper : NSObject

- (instancetype)initWithPixelWidth:(unsigned int)width pixelHeight:(unsigned int)height;

/// Defaults to `'ARGB'`, which makes grayscale assets 32-bit color
@property (nonatomic) unsigned int pixelFormat;

/// Verbatim, unlike the premultiplied `-bitmapContext`
@property (nonatomic, copy, nullable) NSData *pixelData;
@property (readonly) unsigned long long rowbytes;

- (unsigned int)sourceAlphaInfo;
- (void)setSourceAlphaInfo:(unsigned int)alphaInfo;

/// Lazy, and NULL for an unsupported pixel format
- (nullable CGContextRef)bitmapContext;

@end

NS_ASSUME_NONNULL_END
