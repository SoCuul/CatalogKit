#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>

#import "CAState.h"

@class CAStateController;

NS_ASSUME_NONNULL_BEGIN

@protocol CAStateControllerDelegate <NSObject>

@optional
- (void)stateController:(CAStateController *)controller didSetStateOfLayer:(CALayer *)layer;

@end


@interface CAStateController : NSObject

@property (weak, nullable) id<CAStateControllerDelegate> delegate;

- (instancetype)initWithLayer:(CALayer *)layer;

- (nullable CAState *)stateOfLayer:(CALayer *)layer;
- (void)setState:(nullable CAState *)state ofLayer:(CALayer *)layer transitionSpeed:(float)speed;
- (void)cancelTimers;

@end

NS_ASSUME_NONNULL_END
