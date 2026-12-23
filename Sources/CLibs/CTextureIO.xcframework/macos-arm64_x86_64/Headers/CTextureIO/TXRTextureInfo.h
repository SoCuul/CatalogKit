#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface TXRTextureInfo : NSObject

@property (nonatomic) unsigned long long pixelFormat;
@property (nonatomic) unsigned long long alphaInfo;
@property (nonatomic) unsigned long long mipmapLevelCount;
@property (nonatomic) unsigned long long arrayLength;
@property (nonatomic) BOOL cubemap;

@property (readonly, nullable) NSError *error;

@end

NS_ASSUME_NONNULL_END
