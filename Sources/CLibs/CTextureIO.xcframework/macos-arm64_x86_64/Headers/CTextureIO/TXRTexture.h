#import <Foundation/Foundation.h>

#import "TXRBuffer.h"
#import "TXRDataSourceProvider.h"
#import "TXRMipmapLevel.h"

NS_ASSUME_NONNULL_BEGIN

@interface TXRTexture : NSObject <NSCopying>

@property (nonatomic, readonly) unsigned long long pixelFormat;
@property (nonatomic, readonly) BOOL cubemap;
@property (readonly, nullable) NSArray<TXRMipmapLevel *> *mipmapLevels;

- (nullable instancetype)initWithDataSourceProvider:(id<TXRDataSourceProvider>)provider;

- (void)reformat:(unsigned long long)pixelFormat
    gammaDegamma:(BOOL)gammaDegamma
 bufferAllocator:(id<TXRBufferAllocator>)allocator
           error:(NSError *_Nullable *_Nullable)error;

@end

NS_ASSUME_NONNULL_END
