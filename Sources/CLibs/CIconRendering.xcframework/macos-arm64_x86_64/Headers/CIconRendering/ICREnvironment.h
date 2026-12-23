#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

API_AVAILABLE(macos(26.1))
@interface ICREnvironment : NSObject

@property (class, readonly) ICREnvironment *currentEnvironment;

@property (nonatomic, readonly) NSString *projectVersion;
@property (nonatomic, readonly) BOOL isUsingSoftwareRenderer;
@property (nonatomic, readonly) NSString *infoString;

@end

NS_ASSUME_NONNULL_END
