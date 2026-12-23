#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#pragma mark - Rendition Keys

/// Key lists end at the first token with a zero identifier
struct _renditionkeytoken {
    unsigned short identifier;
    unsigned short value;
};

#pragma mark - Geometry

typedef struct {
    double top;
    double left;
    double bottom;
    double right;
} _cuiEdgeInsets;

typedef struct {
    CGSize edgeBottomLeft;
    CGSize edgeTopRight;
    CGSize imageSize;
} _csiSlicingMetrics;

#pragma mark - Colors

struct _rgbquad {
    unsigned int b:8;
    unsigned int g:8;
    unsigned int r:8;
    unsigned int a:8;
};

/// `version` is always 1, and bit 0 of `flags` is `excludeFromFilter`
struct _colordef {
    unsigned int version;
    unsigned int flags;
    struct _rgbquad rgba;
};

typedef struct {
    double red;
    double green;
    double blue;
    double alpha;
} _psdGradientColor;

#pragma mark - Effects

typedef union {
    double floatValue;
    unsigned long long intValue;
    struct _rgbcolor {
        unsigned char r;
        unsigned char g;
        unsigned char b;
    } colorValue;
    short angleValue;
    unsigned int enumValue;
} _csiEffectValue;
