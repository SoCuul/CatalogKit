#import <Foundation/Foundation.h>

#import "TXRImage.h"

NS_ASSUME_NONNULL_BEGIN

@interface TXRArrayElement : NSObject <NSCopying>

@property (readonly, nullable) NSArray<TXRImage *> *faces;

@end

NS_ASSUME_NONNULL_END
