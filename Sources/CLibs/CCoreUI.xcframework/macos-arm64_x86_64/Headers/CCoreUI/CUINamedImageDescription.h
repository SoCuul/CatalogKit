#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedImageDescription : NSObject

@property (nonatomic) double scale;
@property (nonatomic) long long idiom;
@property (nonatomic) long long subtype;
@property (nonatomic) long long sizeClassHorizontal;
@property (nonatomic) long long sizeClassVertical;
@property (nonatomic) long long displayGamut;
@property (nonatomic) long long layoutDirection;
@property (nonatomic, copy, nullable) NSString *appearanceName;

@property (nonatomic) long long imageType;
@property (nonatomic) int blendMode;
@property (nonatomic) long long templateRenderingMode;
@property (nonatomic) BOOL isTemplate;
@property (nonatomic) int exifOrientation;
@property (nonatomic) long long resizingMode;
@property (nonatomic) _cuiEdgeInsets edgeInsets;
@property (nonatomic) _cuiEdgeInsets alignmentEdgeInsets;

@end

NS_ASSUME_NONNULL_END
