#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol TXRDataSourceProvider <NSObject>

- (nullable id)provideTextureInfo;
- (nullable id)provideImageInfoAtLevel:(unsigned long long)level
                               element:(unsigned long long)element
                                  face:(unsigned long long)face;

@end

NS_ASSUME_NONNULL_END
