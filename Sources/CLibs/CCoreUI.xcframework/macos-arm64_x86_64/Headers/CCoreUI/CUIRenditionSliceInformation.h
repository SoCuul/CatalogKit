#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUIRenditionSliceInformation : NSObject <NSCopying>

- (instancetype)initWithRenditionType:(long long)renditionType
                      destinationRect:(CGRect)destinationRect
                         topLeftInset:(CGSize)topLeftInset
                     bottomRightInset:(CGSize)bottomRightInset;
- (instancetype)initWithSliceInformation:(CUIRenditionSliceInformation *)sliceInformation
                         destinationRect:(CGRect)destinationRect;

@property (nonatomic, readonly) long long renditionType;
@property (nonatomic, readonly) CGRect destinationRect;
@property (nonatomic, readonly) _cuiEdgeInsets edgeInsets;

- (double)positionOfSliceBoundary:(unsigned long long)boundary;

- (CGSize)_topLeftCapSize;
- (CGSize)_bottomRightCapSize;

@end

NS_ASSUME_NONNULL_END
