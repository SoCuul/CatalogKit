#import <Foundation/Foundation.h>

#import "TXRBuffer.h"

NS_ASSUME_NONNULL_BEGIN

/// One face of one array element of one mipmap level.
@interface TXRImage : NSObject <NSCopying>

@property (nonatomic, readonly, nullable) id<TXRBuffer> buffer;
@property (nonatomic, readonly) unsigned long long offset;
@property (nonatomic, readonly) unsigned long long bytesPerRow;
@property (nonatomic, readonly) unsigned long long bytesPerImage;

@property (nonatomic, readonly, nullable) NSError *error;

@end

NS_ASSUME_NONNULL_END
