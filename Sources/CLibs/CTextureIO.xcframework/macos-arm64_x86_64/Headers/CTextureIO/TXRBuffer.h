#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol TXRBufferMap <NSObject>

@property (nonatomic, readonly, nullable) void *bytes;

@end


@protocol TXRBuffer <NSObject, NSCopying>

- (nullable id<TXRBufferMap>)map;

@end


@protocol TXRBufferAllocator <NSObject>

- (id<TXRBuffer>)newBufferWithLength:(unsigned long long)length;

@end

NS_ASSUME_NONNULL_END
