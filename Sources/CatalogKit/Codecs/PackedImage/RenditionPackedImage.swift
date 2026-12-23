import CoreGraphics

/// A packed-atlas member: pixels borrowed from a shared sheet, plus the rect they were borrowed from.
///
/// Editing ``frameInTarget`` moves or resizes the member within the sheet.
public struct RenditionPackedImage {

    /// This member's pixels on the canvas they were authored on.
    public var image: CGImage

    /// The packed sheet's rendition key.
    public var target: RenditionKey

    /// This member's rect within the sheet.
    public var frameInTarget: CGRect

    public init(image: CGImage, target: RenditionKey, frameInTarget: CGRect) {
        self.image = image
        self.target = target
        self.frameInTarget = frameInTarget
    }

}
