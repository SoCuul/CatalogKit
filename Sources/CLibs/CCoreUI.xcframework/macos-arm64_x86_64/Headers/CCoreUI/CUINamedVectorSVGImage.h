#import <Foundation/Foundation.h>

#import "CUINamedVectorImage.h"

struct CGSVGDocument;

NS_ASSUME_NONNULL_BEGIN

@interface CUINamedVectorSVGImage : CUINamedVectorImage

@property (nonatomic, readonly, nullable) struct CGSVGDocument *svgDocument;

@end

NS_ASSUME_NONNULL_END
