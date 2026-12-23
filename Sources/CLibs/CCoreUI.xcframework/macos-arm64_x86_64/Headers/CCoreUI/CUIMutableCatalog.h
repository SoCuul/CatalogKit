#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#import "CUICatalog.h"

@class CUINamedImageDescription;

NS_ASSUME_NONNULL_BEGIN

@interface CUIMutableCatalog : CUICatalog

// Fails when the backing store can't be created (with a reason)
- (nullable instancetype)initWithName:(nullable NSString *)name;
- (nullable instancetype)initWithName:(nullable NSString *)name
                           fromBundle:(nullable NSBundle *)bundle
                                error:(NSError *_Nullable *_Nullable)error;

- (void)insertCGImage:(CGImageRef)image withName:(NSString *)name andDescription:(CUINamedImageDescription *)description;
- (void)insertCGImage:(CGImageRef)image
                 name:(NSString *)name
                scale:(double)scale
                idiom:(long long)idiom
              subtype:(long long)subtype;
- (void)removeImageNamed:(NSString *)name withDescription:(CUINamedImageDescription *)description;
- (void)removeImageNamed:(NSString *)name scale:(double)scale idiom:(long long)idiom subtype:(long long)subtype;

@end

NS_ASSUME_NONNULL_END
