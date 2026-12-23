#import <Foundation/Foundation.h>

#import "TXRBuffer.h"

NS_ASSUME_NONNULL_BEGIN

@interface TXRImageInfo : NSObject

@property (nonatomic, strong, nullable) id<TXRBuffer> buffer;
@property (nonatomic) unsigned long long offset;
@property (nonatomic) unsigned long long bytesPerRow;
@property (nonatomic) unsigned long long bytesPerImage;

@property (strong, nullable) NSError *error;

@end

NS_ASSUME_NONNULL_END
