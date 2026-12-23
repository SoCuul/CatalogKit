#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>

#import "CoreUITypes.h"

@class CUINamedIconLayerStack, CUINamedLookup, CUIStructuredThemeStore;

NS_ASSUME_NONNULL_BEGIN

@interface CUICatalog : NSObject

+ (nullable instancetype)defaultUICatalogForBundle:(NSBundle *)bundle;
+ (BOOL)isValidAssetStorageWithURL:(NSURL *)url;
+ (BOOL)isValidLCRWithBytes:(const void *)bytes length:(unsigned long long)length;

- (nullable instancetype)initWithURL:(NSURL *)url error:(NSError *_Nullable *_Nullable)error;
- (nullable instancetype)initWithBytes:(const void *)bytes length:(unsigned long long)length error:(NSError *_Nullable *_Nullable)error;
- (nullable instancetype)initWithName:(NSString *)name fromBundle:(NSBundle *)bundle;
- (nullable instancetype)initWithName:(NSString *)name fromBundle:(NSBundle *)bundle error:(NSError *_Nullable *_Nullable)error;

@property (nonatomic) unsigned long long storageRef;

- (nullable CUIStructuredThemeStore *)_themeStore;
- (unsigned long long)_themeRef;
- (id)appearanceNames;
- (nullable NSString *)_nameForAppearanceIdentifier:(long long)identifier;
- (void)clearCachedImageResources;

#pragma mark - Enumeration

- (void)enumerateNamedLookupsUsingBlock:(void (^)(id lookup))block;
- (id)allImageNames;
- (nullable id)imagesWithName:(NSString *)name;
- (BOOL)imageExistsWithName:(NSString *)name;
- (BOOL)imageExistsWithName:(NSString *)name scaleFactor:(double)scale;

#pragma mark - Named Lookups

- (nullable id)namedLookupWithName:(NSString *)name scaleFactor:(double)scale;
- (nullable id)namedLookupWithName:(NSString *)name
                       scaleFactor:(double)scale
                       deviceIdiom:(long long)idiom
                     deviceSubtype:(unsigned long long)subtype
               sizeClassHorizontal:(long long)sizeClassHorizontal
                 sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)namedLookupWithName:(NSString *)name
                       scaleFactor:(double)scale
                       deviceIdiom:(long long)idiom
                     deviceSubtype:(unsigned long long)subtype
                      displayGamut:(long long)displayGamut
                   layoutDirection:(long long)layoutDirection
               sizeClassHorizontal:(long long)sizeClassHorizontal
                 sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)namedLookupWithName:(NSString *)name
                       scaleFactor:(double)scale
                       deviceIdiom:(long long)idiom
                     deviceSubtype:(unsigned long long)subtype
                      displayGamut:(long long)displayGamut
                   layoutDirection:(long long)layoutDirection
               sizeClassHorizontal:(long long)sizeClassHorizontal
                 sizeClassVertical:(long long)sizeClassVertical
                    appearanceName:(nullable NSString *)appearanceName;

- (nullable id)defaultNamedAssetWithScaleFactor:(double)scale
                                    deviceIdiom:(long long)idiom
                                  deviceSubtype:(unsigned long long)subtype
                            sizeClassHorizontal:(long long)sizeClassHorizontal
                              sizeClassVertical:(long long)sizeClassVertical;

+ (nullable id)bestMatchUsingImages:(NSArray *)images
                        scaleFactor:(double)scale
                        deviceIdiom:(long long)idiom
                      deviceSubtype:(unsigned long long)subtype;
+ (nullable id)bestMatchUsingImages:(NSArray *)images
                        scaleFactor:(double)scale
                        deviceIdiom:(long long)idiom
                      deviceSubtype:(unsigned long long)subtype
                sizeClassHorizontal:(long long)sizeClassHorizontal
                  sizeClassVertical:(long long)sizeClassVertical;
+ (nullable id)bestMatchUsingImages:(NSArray *)images
                        scaleFactor:(double)scale
                        deviceIdiom:(long long)idiom
                       displayGamut:(unsigned long long)displayGamut
                      deviceSubtype:(unsigned long long)subtype
                sizeClassHorizontal:(long long)sizeClassHorizontal
                  sizeClassVertical:(long long)sizeClassVertical;
+ (nullable id)bestMatchUsingImages:(NSArray *)images
                        scaleFactor:(double)scale
                        deviceIdiom:(long long)idiom
                      deviceSubtype:(unsigned long long)subtype
                       displayGamut:(unsigned long long)displayGamut
                    layoutDirection:(unsigned long long)layoutDirection
                sizeClassHorizontal:(long long)sizeClassHorizontal
                  sizeClassVertical:(long long)sizeClassVertical;
/// `getAttributeValue` is a block
+ (nullable id)bestMatchUsingObjects:(NSArray *)objects
              getAttributeValueUsing:(id)getAttributeValue
                         scaleFactor:(double)scale
                         deviceIdiom:(long long)idiom
                       deviceSubtype:(unsigned long long)subtype
                        displayGamut:(long long)displayGamut
                    deploymentTarget:(long long)deploymentTarget
                     layoutDirection:(long long)layoutDirection
                 sizeClassHorizontal:(long long)sizeClassHorizontal
                   sizeClassVertical:(long long)sizeClassVertical
                         memoryClass:(long long)memoryClass
             graphicsFeatureSetClass:(long long)graphicsClass
               graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
          deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;
/// `getAttributeValue` is a block
+ (nullable id)bestMatchUsingObjects:(NSArray *)objects
              getAttributeValueUsing:(id)getAttributeValue
                         scaleFactor:(double)scale
                         deviceIdiom:(long long)idiom
                       deviceSubtype:(unsigned long long)subtype
                        displayGamut:(long long)displayGamut
                    deploymentTarget:(long long)deploymentTarget
                     layoutDirection:(long long)layoutDirection
                 sizeClassHorizontal:(long long)sizeClassHorizontal
                   sizeClassVertical:(long long)sizeClassVertical
                         memoryClass:(long long)memoryClass
             graphicsFeatureSetClass:(long long)graphicsClass
               graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
          deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder
                            platform:(long long)platform;

#pragma mark - Images

- (nullable id)imageWithName:(NSString *)name scaleFactor:(double)scale;
- (nullable id)imageWithName:(NSString *)name scaleFactor:(double)scale appearanceName:(nullable NSString *)appearanceName;
- (nullable id)imageWithName:(NSString *)name scaleFactor:(double)scale deviceIdiom:(long long)idiom;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
              appearanceName:(nullable NSString *)appearanceName;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
              appearanceName:(nullable NSString *)appearanceName;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
         sizeClassHorizontal:(long long)sizeClassHorizontal
           sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
         sizeClassHorizontal:(long long)sizeClassHorizontal
           sizeClassVertical:(long long)sizeClassVertical
              appearanceName:(nullable NSString *)appearanceName;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                displayGamut:(long long)displayGamut
             layoutDirection:(long long)layoutDirection;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                displayGamut:(long long)displayGamut
             layoutDirection:(long long)layoutDirection
              appearanceName:(nullable NSString *)appearanceName;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
                displayGamut:(long long)displayGamut
             layoutDirection:(long long)layoutDirection
         sizeClassHorizontal:(long long)sizeClassHorizontal
           sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
                displayGamut:(long long)displayGamut
             layoutDirection:(long long)layoutDirection
         sizeClassHorizontal:(long long)sizeClassHorizontal
           sizeClassVertical:(long long)sizeClassVertical
              appearanceName:(nullable NSString *)appearanceName;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
                displayGamut:(long long)displayGamut
             layoutDirection:(long long)layoutDirection
         sizeClassHorizontal:(long long)sizeClassHorizontal
           sizeClassVertical:(long long)sizeClassVertical
                 memoryClass:(long long)memoryClass
               graphicsClass:(long long)graphicsClass;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
                displayGamut:(long long)displayGamut
             layoutDirection:(long long)layoutDirection
         sizeClassHorizontal:(long long)sizeClassHorizontal
           sizeClassVertical:(long long)sizeClassVertical
                 memoryClass:(unsigned long long)memoryClass
               graphicsClass:(unsigned long long)graphicsClass
       graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
  deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
                displayGamut:(long long)displayGamut
             layoutDirection:(long long)layoutDirection
         sizeClassHorizontal:(long long)sizeClassHorizontal
           sizeClassVertical:(long long)sizeClassVertical
                 memoryClass:(unsigned long long)memoryClass
               graphicsClass:(unsigned long long)graphicsClass
        appearanceIdentifier:(long long)appearanceIdentifier
       graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
  deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;
/// `adjust` is a block
- (nullable id)imageWithName:(NSString *)name
                 scaleFactor:(double)scale
                 deviceIdiom:(long long)idiom
             layoutDirection:(long long)layoutDirection
 adjustRenditionKeyWithBlock:(id)adjust __attribute__((availability(macos, obsoleted=14.0)));

- (nullable id)iconImageWithName:(NSString *)name
                     scaleFactor:(double)scale
                    displayGamut:(unsigned long long)displayGamut
                 layoutDirection:(long long)layoutDirection
                     desiredSize:(CGSize)desiredSize;
- (nullable id)iconImageWithName:(NSString *)name
                     scaleFactor:(double)scale
                    displayGamut:(unsigned long long)displayGamut
                 layoutDirection:(long long)layoutDirection
                     desiredSize:(CGSize)desiredSize
                  appearanceName:(nullable NSString *)appearanceName;
- (nullable id)iconImageWithName:(NSString *)name
                     scaleFactor:(double)scale
                     deviceIdiom:(long long)idiom
                   deviceSubtype:(unsigned long long)subtype
                    displayGamut:(long long)displayGamut
                 layoutDirection:(long long)layoutDirection
             sizeClassHorizontal:(long long)sizeClassHorizontal
               sizeClassVertical:(long long)sizeClassVertical
                     desiredSize:(CGSize)desiredSize;
- (nullable id)iconImageWithName:(NSString *)name
                     scaleFactor:(double)scale
                     deviceIdiom:(long long)idiom
                   deviceSubtype:(unsigned long long)subtype
                    displayGamut:(long long)displayGamut
                 layoutDirection:(long long)layoutDirection
             sizeClassHorizontal:(long long)sizeClassHorizontal
               sizeClassVertical:(long long)sizeClassVertical
                     desiredSize:(CGSize)desiredSize
                  appearanceName:(nullable NSString *)appearanceName;

#pragma mark - Image Atlases

- (nullable id)namedImageAtlasWithName:(NSString *)name scaleFactor:(double)scale;
- (nullable id)namedImageAtlasWithName:(NSString *)name scaleFactor:(double)scale deviceIdiom:(long long)idiom;
- (nullable id)namedImageAtlasWithName:(NSString *)name scaleFactor:(double)scale displayGamut:(unsigned long long)displayGamut;
- (nullable id)namedImageAtlasWithName:(NSString *)name
                           scaleFactor:(double)scale
                           deviceIdiom:(long long)idiom
                          displayGamut:(long long)displayGamut
                         deviceSubtype:(unsigned long long)subtype
                           memoryClass:(unsigned long long)memoryClass
                         graphicsClass:(unsigned long long)graphicsClass
                 graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
            deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;
- (nullable id)parentNamedImageAtlasForImageNamed:(NSString *)name
                                      scaleFactor:(double)scale
                                     displayGamut:(unsigned long long)displayGamut;
- (nullable id)parentNamedImageAtlastForImageNamed:(NSString *)name scaleFactor:(double)scale;
- (void)preloadNamedAtlasWithScaleFactor:(double)scale andNames:(NSArray *)names completionHandler:(id)completionHandler;

#pragma mark - Vectors

- (nullable CGPDFDocumentRef)pdfDocumentWithName:(NSString *)name;
- (nullable CGPDFDocumentRef)pdfDocumentWithName:(NSString *)name appearanceName:(nullable NSString *)appearanceName;

- (nullable id)namedVectorImageWithName:(NSString *)name
                            scaleFactor:(double)scale
                           displayGamut:(long long)displayGamut
                        layoutDirection:(long long)layoutDirection;
- (nullable id)namedVectorImageWithName:(NSString *)name
                            scaleFactor:(double)scale
                           displayGamut:(long long)displayGamut
                        layoutDirection:(long long)layoutDirection
                         appearanceName:(nullable NSString *)appearanceName;
- (nullable id)namedVectorImageWithName:(NSString *)name
                            scaleFactor:(double)scale
                            deviceIdiom:(long long)idiom
                          deviceSubtype:(unsigned long long)subtype
                           displayGamut:(long long)displayGamut
                        layoutDirection:(long long)layoutDirection
                    sizeClassHorizontal:(long long)sizeClassHorizontal
                      sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)namedVectorImageWithName:(NSString *)name
                            scaleFactor:(double)scale
                            deviceIdiom:(long long)idiom
                          deviceSubtype:(unsigned long long)subtype
                           displayGamut:(long long)displayGamut
                        layoutDirection:(long long)layoutDirection
                    sizeClassHorizontal:(long long)sizeClassHorizontal
                      sizeClassVertical:(long long)sizeClassVertical
                         appearanceName:(nullable NSString *)appearanceName;

- (nullable id)namedVectorGlyphWithName:(NSString *)name
                            scaleFactor:(double)scale
                            deviceIdiom:(long long)idiom
                              glyphSize:(long long)glyphSize
                            glyphWeight:(long long)glyphWeight
                         glyphPointSize:(double)glyphPointSize
                         appearanceName:(nullable NSString *)appearanceName;
- (nullable id)namedVectorGlyphWithName:(NSString *)name
                            scaleFactor:(double)scale
                            deviceIdiom:(long long)idiom
                        layoutDirection:(long long)layoutDirection
                              glyphSize:(long long)glyphSize
                            glyphWeight:(long long)glyphWeight
                         glyphPointSize:(double)glyphPointSize
                         appearanceName:(nullable NSString *)appearanceName;

#pragma mark - Colors and Gradients

- (nullable id)colorWithName:(NSString *)name displayGamut:(long long)displayGamut;
- (nullable id)colorWithName:(NSString *)name displayGamut:(long long)displayGamut deviceIdiom:(long long)idiom;
- (nullable id)colorWithName:(NSString *)name
                displayGamut:(long long)displayGamut
              appearanceName:(nullable NSString *)appearanceName;
- (nullable id)colorWithName:(NSString *)name
                displayGamut:(long long)displayGamut
                 deviceIdiom:(long long)idiom
              appearanceName:(nullable NSString *)appearanceName;

- (nullable id)gradientWithName:(NSString *)name
                   displayGamut:(long long)displayGamut
                    deviceIdiom:(long long)idiom
                 appearanceName:(nullable NSString *)appearanceName API_AVAILABLE(macos(26.0));

+ (CGColorRef)newColorByAdjustingLightnessOfColor:(CGColorRef)color darker:(BOOL)darker CF_RETURNS_RETAINED;

#pragma mark - Layer Stacks

- (nullable id)layerStackWithName:(NSString *)name;
- (nullable id)layerStackWithName:(NSString *)name scaleFactor:(double)scale;
- (nullable id)layerStackWithName:(NSString *)name scaleFactor:(double)scale deviceIdiom:(long long)idiom;
- (nullable id)layerStackWithName:(NSString *)name
                      scaleFactor:(double)scale
                      deviceIdiom:(long long)idiom
                    deviceSubtype:(unsigned long long)subtype
              sizeClassHorizontal:(long long)sizeClassHorizontal
                sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)defaultLayerStackWithScaleFactor:(double)scale
                                    deviceIdiom:(long long)idiom
                                  deviceSubtype:(unsigned long long)subtype
                            sizeClassHorizontal:(long long)sizeClassHorizontal
                              sizeClassVertical:(long long)sizeClassVertical;

/// Nil `locale` is the process's preferred language
- (nullable CUINamedIconLayerStack *)iconLayerStackWithName:(NSString *)name
                                                scaleFactor:(double)scale
                                                deviceIdiom:(long long)idiom
                                              deviceSubtype:(unsigned long long)subtype
                                               displayGamut:(unsigned long long)displayGamut
                                             appearanceName:(nullable NSString *)appearanceName
                                                     locale:(nullable NSLocale *)locale API_AVAILABLE(macos(26.0));

#pragma mark - Other Kinds

- (nullable id)textStyleWithName:(NSString *)name displayGamut:(long long)displayGamut;
- (nullable id)textStyleWithName:(NSString *)name
                    displayGamut:(long long)displayGamut
                  appearanceName:(nullable NSString *)appearanceName;
- (nullable id)textStyleWithName:(NSString *)name
                     deviceIdiom:(long long)idiom
                   deviceSubtype:(unsigned long long)subtype
                    displayGamut:(long long)displayGamut
             sizeClassHorizontal:(long long)sizeClassHorizontal
               sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)textStyleWithName:(NSString *)name
                     deviceIdiom:(long long)idiom
                   deviceSubtype:(unsigned long long)subtype
                    displayGamut:(long long)displayGamut
             sizeClassHorizontal:(long long)sizeClassHorizontal
               sizeClassVertical:(long long)sizeClassVertical
                  appearanceName:(nullable NSString *)appearanceName;

- (nullable id)dataWithName:(NSString *)name;
- (nullable id)dataWithName:(NSString *)name appearanceName:(nullable NSString *)appearanceName;
- (nullable id)dataWithName:(NSString *)name
                deviceIdiom:(long long)idiom
              deviceSubtype:(unsigned long long)subtype
                memoryClass:(unsigned long long)memoryClass
              graphicsClass:(unsigned long long)graphicsClass
      graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
 deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;
- (nullable id)dataWithName:(NSString *)name
                deviceIdiom:(long long)idiom
              deviceSubtype:(unsigned long long)subtype
                memoryClass:(unsigned long long)memoryClass
              graphicsClass:(unsigned long long)graphicsClass
       appearanceIdentifier:(long long)appearanceIdentifier
      graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
 deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;

- (nullable id)namedTextureWithName:(NSString *)name scaleFactor:(double)scale;
- (nullable id)namedTextureWithName:(NSString *)name scaleFactor:(double)scale appearanceName:(nullable NSString *)appearanceName;
- (nullable id)namedTextureWithName:(NSString *)name scaleFactor:(double)scale displayGamut:(long long)displayGamut;
- (nullable id)namedTextureWithName:(NSString *)name
                        scaleFactor:(double)scale
                       displayGamut:(long long)displayGamut
                     appearanceName:(nullable NSString *)appearanceName;

- (nullable id)modelWithName:(NSString *)name;
- (nullable id)namedRecognitionGroupWithName:(NSString *)name;

#pragma mark - Style Presets

- (BOOL)hasStylePresetWithName:(NSString *)name;
- (BOOL)hasStylePresetWithName:(NSString *)name styleConfiguration:(nullable id)styleConfiguration;
- (int)blendModeForStylePresetWithName:(NSString *)name styleConfiguration:(nullable id)styleConfiguration;
- (_cuiEdgeInsets)styledInsetsForStylePresetName:(NSString *)name
                              styleConfiguration:(nullable id)styleConfiguration
                                 foregroundColor:(CGColorRef)foregroundColor
                                           scale:(double)scale;
- (nullable CGColorRef)equivalentForegroundColorForStylePresetWithName:(NSString *)name
                                                    styleConfiguration:(nullable id)styleConfiguration;
- (nullable CGColorRef)equivalentForegroundColorForStylePresetWithName:(NSString *)name
                                                    styleConfiguration:(nullable id)styleConfiguration
                                                   baseForegroundColor:(CGColorRef)baseForegroundColor;

- (nullable id)imageByStylingImage:(CGImageRef)image
                   stylePresetName:(NSString *)name
                styleConfiguration:(nullable id)styleConfiguration
                   foregroundColor:(CGColorRef)foregroundColor
                             scale:(double)scale;
- (BOOL)fillStyledRect:(CGRect)rect
             inContext:(CGContextRef)context
       stylePresetName:(NSString *)name
    styleConfiguration:(nullable id)styleConfiguration;
- (BOOL)fillStyledPath:(CGPathRef)path
             inContext:(CGContextRef)context
       stylePresetName:(NSString *)name
    styleConfiguration:(nullable id)styleConfiguration;
- (BOOL)strokeStyledPath:(CGPathRef)path
               inContext:(CGContextRef)context
         stylePresetName:(NSString *)name
      styleConfiguration:(nullable id)styleConfiguration;
- (BOOL)drawGlyphs:(const unsigned short *)glyphs
       atPositions:(const CGPoint *)positions
         inContext:(CGContextRef)context
          withFont:(CTFontRef)font
             count:(unsigned long long)count
   stylePresetName:(NSString *)name
styleConfiguration:(nullable id)styleConfiguration
   foregroundColor:(CGColorRef)foregroundColor;

- (nullable id)newShapeEffectPresetForStylePresetName:(NSString *)name styleConfiguration:(nullable id)styleConfiguration;
- (nullable id)newShapeEffectPresetWithRenditionKey:(id)key;
- (nullable id)newShapeEffectStackForStylePresetName:(NSString *)name
                                  styleConfiguration:(nullable id)styleConfiguration
                                     foregroundColor:(CGColorRef)foregroundColor;
- (nullable id)newTextEffectStackForStylePresetName:(NSString *)name
                                 styleConfiguration:(nullable id)styleConfiguration
                                    foregroundColor:(CGColorRef)foregroundColor;
- (BOOL)canGetShapeEffectRenditionWithKey:(id)key;
- (nullable id)renditionKeyForShapeEffectPresetForStylePresetName:(NSString *)name
                                               styleConfiguration:(nullable id)styleConfiguration;
- (nullable id)renditionKeyForShapeEffectPresetWithStyleID:(unsigned long long)styleID
                                                     state:(long long)state
                                         presentationState:(long long)presentationState
                                                     value:(long long)value
                                                resolution:(unsigned long long)resolution
                                                dimension1:(unsigned long long)dimension1;
- (nullable id)renditionKeyForShapeEffectPresetWithStylePresetName:(NSString *)name
                                                             state:(long long)state
                                                 presentationState:(long long)presentationState
                                                             value:(long long)value
                                                        resolution:(unsigned long long)resolution
                                                        dimension1:(unsigned long long)dimension1
                                                        appearance:(long long)appearance;

- (nullable id)layoutInformationForDrawingInRect:(CGRect)rect context:(CGContextRef)context options:(nullable id)options;
- (BOOL)hasCustomizedAppearanceForWidget:(id)widget;

#pragma mark - Private

- (id)lookupCache;
- (id)negativeCache;
- (id)localObjectCache;
- (void)_setPreferredLocalization:(id)localization;
- (void)_sharedSetup API_AVAILABLE(macos(26.0));
- (unsigned long long)_storageRefForRendition:(id)rendition representsODRContent:(BOOL *)representsODRContent;

- (nullable id)_baseKeyForName:(NSString *)name;
- (nullable id)_baseImageKeyForName:(NSString *)name;
- (nullable id)_baseColorKeyForName:(NSString *)name;
- (nullable id)_baseTextureKeyForName:(NSString *)name;
- (nullable id)_baseAtlasKeyForName:(NSString *)name;
- (nullable id)_baseAtlasContentsKeyForName:(NSString *)name;
- (nullable id)_baseMultisizeImageSetKeyForName:(NSString *)name;
- (nullable id)_baseRecognitionObjectKeyForName:(NSString *)name;
- (nullable id)_baseRecognitionGroupImageSetKeyForName:(NSString *)name;
- (nullable id)_baseVectorGlyphForName:(NSString *)name;
- (nullable id)_baseVectorRenditionKey:(id)key;
- (nullable id)_defaultAssetRenditionKey:(id)key;

- (nullable id)_modelWithName:(NSString *)name;
- (nullable id)_recognitionImageWithName:(NSString *)name;
- (nullable id)_recognitionObjectWithName:(NSString *)name;
- (nullable id)_layerStackWithName:(NSString *)name
                       scaleFactor:(double)scale
                       deviceIdiom:(long long)idiom
                     deviceSubtype:(unsigned long long)subtype
               sizeClassHorizontal:(long long)sizeClassHorizontal
                 sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)_defaultLayerStackWithScaleFactor:(double)scale
                                     deviceIdiom:(long long)idiom
                                   deviceSubtype:(unsigned long long)subtype
                             sizeClassHorizontal:(long long)sizeClassHorizontal
                               sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)_defaultNamedAssetWithScaleFactor:(double)scale
                                     deviceIdiom:(long long)idiom
                                   deviceSubtype:(unsigned long long)subtype
                             sizeClassHorizontal:(long long)sizeClassHorizontal
                               sizeClassVertical:(long long)sizeClassVertical;
- (nullable id)_namedTextureWithName:(NSString *)name scaleFactor:(double)scale appearanceName:(nullable NSString *)appearanceName;
- (nullable id)_namedTextureWithName:(NSString *)name
                         scaleFactor:(double)scale
                        displayGamut:(long long)displayGamut
                      appearanceName:(nullable NSString *)appearanceName;
- (nullable id)_namedImageAtlasWithName:(NSString *)name
                            scaleFactor:(double)scale
                            deviceIdiom:(long long)idiom
                           displayGamut:(long long)displayGamut
                          deviceSubtype:(unsigned long long)subtype
                            memoryClass:(unsigned long long)memoryClass
                          graphicsClass:(unsigned long long)graphicsClass
                  graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
             deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;
- (nullable id)_dataWithName:(NSString *)name
                 deviceIdiom:(long long)idiom
               deviceSubtype:(unsigned long long)subtype
                 memoryClass:(unsigned long long)memoryClass
               graphicsClass:(unsigned long long)graphicsClass
        appearanceIdentifier:(long long)appearanceIdentifier
       graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
  deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder;

- (BOOL)_effectStyle:(unsigned long long *)style
               state:(long long *)state
   presentationState:(long long *)presentationState
               value:(long long *)value
          resolution:(unsigned long long *)resolution
          dimension1:(unsigned long long *)dimension1
          appearance:(long long *)appearance
fromStyleConfiguration:(nullable id)styleConfiguration;
- (BOOL)_doStyledQuartzDrawingInContext:(CGContextRef)context
                               inBounds:(CGRect)bounds
                        stylePresetName:(NSString *)name
                     styleConfiguration:(nullable id)styleConfiguration
                         drawingHandler:(id)drawingHandler;

// Folded into the above in macOS 14
- (nullable id)_imageWithName:(NSString *)name
                  scaleFactor:(double)scale
                  deviceIdiom:(long long)idiom
                deviceSubtype:(unsigned long long)subtype
                 displayGamut:(long long)displayGamut
              layoutDirection:(long long)layoutDirection
          sizeClassHorizontal:(long long)sizeClassHorizontal
            sizeClassVertical:(long long)sizeClassVertical
                  memoryClass:(unsigned long long)memoryClass
                graphicsClass:(unsigned long long)graphicsClass
         appearanceIdentifier:(long long)appearanceIdentifier
        graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
   deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder __attribute__((availability(macos, obsoleted=14.0)));
- (nullable id)_namedLookupWithName:(NSString *)name
                        scaleFactor:(double)scale
                        deviceIdiom:(long long)idiom
                      deviceSubtype:(unsigned long long)subtype
                       displayGamut:(long long)displayGamut
                    layoutDirection:(long long)layoutDirection
                sizeClassHorizontal:(long long)sizeClassHorizontal
                  sizeClassVertical:(long long)sizeClassVertical
                     appearanceName:(nullable NSString *)appearanceName __attribute__((availability(macos, obsoleted=14.0)));
- (nullable id)_namedVectorImageWithName:(NSString *)name
                             scaleFactor:(double)scale
                             deviceIdiom:(long long)idiom
                           deviceSubtype:(unsigned long long)subtype
                            displayGamut:(long long)displayGamut
                         layoutDirection:(long long)layoutDirection
                     sizeClassHorizontal:(long long)sizeClassHorizontal
                       sizeClassVertical:(long long)sizeClassVertical
                    appearanceIdentifier:(long long)appearanceIdentifier __attribute__((availability(macos, obsoleted=14.0)));
- (nullable id)_resolvedRenditionKeyForName:(NSString *)name
                                scaleFactor:(double)scale
                                deviceIdiom:(long long)idiom
                              deviceSubtype:(unsigned long long)subtype
                               displayGamut:(long long)displayGamut
                            layoutDirection:(long long)layoutDirection
                        sizeClassHorizontal:(long long)sizeClassHorizontal
                          sizeClassVertical:(long long)sizeClassVertical
                                memoryClass:(unsigned long long)memoryClass
                              graphicsClass:(unsigned long long)graphicsClass
                      graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
                 deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder
                       withBaseKeySelector:(SEL)baseKeySelector
                adjustRenditionKeyWithBlock:(nullable id)adjust __attribute__((availability(macos, obsoleted=14.0)));
- (nullable id)_resolvedRenditionKeyFromThemeRef:(unsigned long long)themeRef
                                     withBaseKey:(id)baseKey
                                     scaleFactor:(double)scale
                                     deviceIdiom:(long long)idiom
                                   deviceSubtype:(unsigned long long)subtype
                                    displayGamut:(long long)displayGamut
                                 layoutDirection:(long long)layoutDirection
                             sizeClassHorizontal:(long long)sizeClassHorizontal
                               sizeClassVertical:(long long)sizeClassVertical
                                     memoryClass:(unsigned long long)memoryClass
                                   graphicsClass:(unsigned long long)graphicsClass
                           graphicsFallBackOrder:(nullable NSArray *)graphicsFallBackOrder
                      deviceSubtypeFallBackOrder:(nullable NSArray *)deviceSubtypeFallBackOrder
                     adjustRenditionKeyWithBlock:(nullable id)adjust __attribute__((availability(macos, obsoleted=14.0)));

@end

NS_ASSUME_NONNULL_END
