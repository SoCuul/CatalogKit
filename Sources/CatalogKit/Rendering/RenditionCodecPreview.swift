import CCoreUI
import CoreGraphics
import Foundation

protocol RenditionCodecPreview: RenditionCodec {

    static func preview(_ context: PreviewContext) -> CGImage?

    static func naturalSize(_ content: RenditionContent, raw: CUIThemeRendition?) -> CGSize?

}


extension RenditionCodecPreview {

    // A gradient ramp or an effect draws at whatever size it is asked for
    static func naturalSize(_ content: RenditionContent, raw: CUIThemeRendition?) -> CGSize? { nil }

}


extension RenditionCodecRegistry {

    static func previewCodec(for content: RenditionContent) -> (any RenditionCodecPreview.Type)? {
        codec(for: content) as? any RenditionCodecPreview.Type
    }

}


// MARK: - PreviewContext

struct PreviewContext {

    enum Size {

        case natural(scale: CGFloat)

        case pixels(CGSize)

        case points(CGSize, scale: CGFloat)
    }


    // MARK: -

    let content: RenditionContent

    let raw: CUIThemeRendition?

    let size: Size

    let color: (String) -> CGColor?

}
