#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TXRPixelFormatInfo : NSObject

+ (unsigned char)pixelBytes:(unsigned long long)format;
+ (unsigned char)componentsPerPixel:(unsigned long long)format;
+ (BOOL)hasAlpha:(unsigned long long)format;
+ (BOOL)isFloat:(unsigned long long)format;
+ (BOOL)isInteger:(unsigned long long)format;
+ (BOOL)isGammaEncoded:(unsigned long long)format;
+ (BOOL)isSRGB:(unsigned long long)format;

+ (BOOL)isCompressed:(unsigned long long)format;
+ (BOOL)isASTC:(unsigned long long)format;
+ (BOOL)isBC1to5:(unsigned long long)format;
+ (BOOL)isBC6to7:(unsigned long long)format;
+ (BOOL)isETC2:(unsigned long long)format;
+ (BOOL)isPVRTC:(unsigned long long)format;

@end

NS_ASSUME_NONNULL_END
