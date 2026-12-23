#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

@interface CAState : NSObject <NSSecureCoding, NSCopying>

@property (copy) NSString *name;
@property (getter=isInitial) BOOL initial;

@end


@interface CALayer (CAState)

@property (copy, nullable) NSArray<CAState *> *states;

- (nullable CAState *)stateWithName:(NSString *)name;

@end

NS_ASSUME_NONNULL_END
