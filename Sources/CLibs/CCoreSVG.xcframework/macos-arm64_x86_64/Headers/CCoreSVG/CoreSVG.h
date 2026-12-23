#import <CoreGraphics/CoreGraphics.h>

CF_ASSUME_NONNULL_BEGIN

typedef CF_ENUM(int32_t, CGSVGNodeType) {
    CGSVGNodeTypeRoot = 0,
    CGSVGNodeTypeGroup = 1,
    CGSVGNodeTypeShape = 2,
};

/// A parsed SVG document, reference counted by hand:
/// a `Create` call or `CGSVGDocumentRetain` hands over a reference that `CGSVGDocumentRelease` gives back.
typedef struct CGSVGDocument *CGSVGDocumentRef;

// Nodes are owned by their document, so none of the getters below retain
typedef struct CGSVGNode *CGSVGNodeRef;
typedef struct CGSVGAttributeMap *CGSVGAttributeMapRef;
typedef struct CGSVGAttribute *CGSVGAttributeRef;
typedef int32_t CGSVGAtom;

CGSVGDocumentRef _Nullable CGSVGDocumentCreateFromData(CFDataRef data, CFDictionaryRef _Nullable options);
CGSVGDocumentRef CGSVGDocumentRetain(CGSVGDocumentRef document);
void CGSVGDocumentRelease(CGSVGDocumentRef document);

CGSize CGSVGDocumentGetCanvasSize(CGSVGDocumentRef document);
CGSVGNodeRef CGSVGDocumentGetRootNode(CGSVGDocumentRef);
CGRect CGSVGRootNodeGetViewbox(CGSVGNodeRef);
CGSVGNodeType CGSVGNodeGetType(CGSVGNodeRef);
size_t CGSVGNodeGetChildCount(CGSVGNodeRef);
CGSVGNodeRef CGSVGNodeGetChildAtIndex(CGSVGNodeRef, size_t);

CGSVGNodeRef _Nullable CGSVGNodeFindChildWithStringIdentifier(CGSVGNodeRef, CFStringRef);

CGSVGAttributeMapRef CGSVGNodeGetAttributeMap(CGSVGNodeRef);
/// `name` carries its selector's leading dot, as in `.monochrome-0`.
CGSVGAttributeMapRef _Nullable CGSVGDocumentGetNamedStyle(CGSVGDocumentRef, CFStringRef name);
CGSVGAttributeRef _Nullable CGSVGAttributeMapGetAttribute(CGSVGAttributeMapRef, CGSVGAtom);
void CGSVGAttributeMapEnumerate(CGSVGAttributeMapRef, void (^ CF_NOESCAPE)(CGSVGAtom, CGSVGAttributeRef, bool *stop));
CGSVGAtom CGSVGAtomFromString(CFStringRef);
CFStringRef CGSVGAtomCopyString(CGSVGAtom) CF_RETURNS_RETAINED;
CFStringRef CGSVGAttributeCopyString(CGSVGAttributeRef) CF_RETURNS_RETAINED;
bool CGSVGAttributeGetTransform(CGSVGAttributeRef, CGAffineTransform *);

void CGContextDrawSVGDocument(CGContextRef context, CGSVGDocumentRef document);

/// Nonzero on success
int CGSVGDocumentWriteToURL(CGSVGDocumentRef document, CFURLRef url, CFDictionaryRef _Nullable options);
/// Appends to `data`, which must be mutable. Nonzero on success.
int CGSVGDocumentWriteToData(CGSVGDocumentRef document, CFMutableDataRef data, CFDictionaryRef _Nullable options);

CF_ASSUME_NONNULL_END
