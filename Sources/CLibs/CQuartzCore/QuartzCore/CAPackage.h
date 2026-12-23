#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

extern NSString *const kCAPackageTypeArchive;
extern NSString *const kCAPackageTypeCAMLBundle;

@interface CAPackage : NSObject

@property (nonatomic, readonly, nullable) CALayer *rootLayer;
/// Whether the archive's geometry is y-down. Set on the package, not on its root layer.
@property (nonatomic, readonly, getter=isGeometryFlipped) BOOL geometryFlipped;

+ (nullable instancetype)packageWithContentsOfURL:(NSURL *)url
                                             type:(NSString *)type
                                          options:(nullable NSDictionary *)options
                                            error:(NSError *_Nullable *_Nullable)error;
+ (nullable instancetype)packageWithData:(NSData *)data
                                    type:(NSString *)type
                                 options:(nullable NSDictionary *)options
                                   error:(NSError *_Nullable *_Nullable)error;

- (NSArray<NSString *> *)publishedObjectNames;
- (nullable id)publishedObjectWithName:(NSString *)name;

- (NSDictionary<NSString *, Class> *)substitutedClasses;
- (void)foreachLayer:(void (^)(CALayer *layer))block;

@end

NS_ASSUME_NONNULL_END
