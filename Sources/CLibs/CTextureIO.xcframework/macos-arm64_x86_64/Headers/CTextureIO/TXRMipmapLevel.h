#import <Foundation/Foundation.h>

#import "TXRArrayElement.h"

NS_ASSUME_NONNULL_BEGIN

@interface TXRMipmapLevel : NSObject <NSCopying>

@property (readonly, nullable) NSArray<TXRArrayElement *> *elements;

@end

NS_ASSUME_NONNULL_END
