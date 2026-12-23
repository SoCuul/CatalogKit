import CoreGraphics

// IconRendering's ramp for an automatic gradient: its color, then a lighter or darker, more saturated copy
struct AutomaticGradientRamp {

    // One ramp per generation of the icon design
    static let generation26 = AutomaticGradientRamp(
        basePosition: 0.3,
        dimLightening: 0.2,
        midDimLightening: 0.25,
        midBrightLightening: 0.3,
        brightLightening: -0.1,
        saturationBoost: 0.2
    )
    static let generation27 = AutomaticGradientRamp(
        basePosition: 0,
        dimLightening: 0.04,
        midDimLightening: 0.08,
        midBrightLightening: 0.15,
        brightLightening: -0.05,
        saturationBoost: 0.2
    )

    var basePosition: Double
    var dimLightening: Double
    var midDimLightening: Double
    var midBrightLightening: Double
    var brightLightening: Double
    var saturationBoost: Double

    func stops(around base: CGColor) -> [(color: CGColor, location: Double)] {
        guard let components = base.sRGBComponents else { return [(base, 0)] }

        let rgb = [Double(components.red), Double(components.green), Double(components.blue)]
        func luma(_ rgb: [Double]) -> Double { 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2] }

        let lightening: Double
        switch luma(rgb) {
            case ...0.25: lightening = dimLightening
            case ...0.5: lightening = midDimLightening
            case ...0.75: lightening = midBrightLightening
            default: lightening = brightLightening
        }

        // Toward white when positive, toward black when negative
        let lightened = rgb.map { lightening > 0 ? $0 + lightening * (1 - $0) : $0 * (1 + lightening) }
        let lightenedLuma = luma(lightened)
        let boosted = lightened.map { min(max(lightenedLuma + (1 + saturationBoost) * ($0 - lightenedLuma), 0), 1) }

        guard let partner = CGColor(colorSpace: .sRGBSpace, components: boosted.map { CGFloat($0) } + [components.alpha])
            else { return [(base, 0)] }

        // The lighter color always leads, so a bright base opens the ramp and every other one closes it
        return lightening > 0
            ? [(partner, 0), (base, 1 - basePosition)]
            : [(base, basePosition), (partner, 1)]
    }

}
