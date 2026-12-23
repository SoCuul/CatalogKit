#import <Foundation/Foundation.h>

#import "CUINamedLookup.h"

NS_ASSUME_NONNULL_BEGIN

@interface CUITextStyle : CUINamedLookup

@property (nonatomic, readonly) NSString *fontName;
@property (nonatomic, readonly) double fontSize;
@property (nonatomic, readonly) double maxPointSize;
@property (nonatomic, readonly) double minPointSize;
@property (nonatomic, readonly) long long scalingStyle;
@property (nonatomic, readonly) long long alignment;

@end

NS_ASSUME_NONNULL_END
