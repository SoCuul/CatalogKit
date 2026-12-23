#import <Foundation/Foundation.h>

#import "TXRBuffer.h"

NS_ASSUME_NONNULL_BEGIN

@interface TXRDefaultBufferAllocator : NSObject <TXRBufferAllocator>

+ (id<TXRBuffer>)newBufferWithLength:(unsigned long long)length;

@end

NS_ASSUME_NONNULL_END
