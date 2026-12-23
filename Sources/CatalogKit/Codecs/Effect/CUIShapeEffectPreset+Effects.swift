import CCoreUI
import CoreGraphics

extension CUIShapeEffectPreset {

    var decodedEffects: [RenditionEffect] {
        (0 ..< effectCount()).map(effect(at:))
    }

    var isFullyModeled: Bool {
        !decodedEffects.contains { $0.kind == nil }
    }

    // Slot by slot: `layerEffectsRepresentation` loses order, merges same-kind effects,
    // drops a fill's tintable flag and reads every bevel as Inner.
    private func effect(at index: UInt64) -> RenditionEffect {
        let type = effectType(at: index)

        switch type {
            case EffectType.colorFill:
                return .colorOverlay(RenditionEffect.ColorOverlay(
                    color: color(.color, at: index),
                    opacity: float(.opacity, at: index),
                    blendMode: blendMode(at: index),
                    isTintable: int(.tintable, at: index) != 0
                ))

            case EffectType.gradientFill:
                return .gradientOverlay(RenditionEffect.GradientOverlay(
                    topColor: color(.color, at: index),
                    bottomColor: color(.color2, at: index),
                    opacity: float(.opacity, at: index),
                    blendMode: blendMode(at: index)
                ))

            case EffectType.dropShadow:
                return .dropShadow(RenditionEffect.DropShadow(
                    color: color(.color, at: index),
                    opacity: float(.opacity, at: index),
                    blendMode: blendMode(at: index),
                    blurSize: int(.blur, at: index),
                    spread: int(.spread, at: index),
                    distance: int(.offset, at: index),
                    angle: angle(at: index)
                ))

            case EffectType.innerShadow:
                return .innerShadow(RenditionEffect.InnerShadow(
                    color: color(.color, at: index),
                    opacity: float(.opacity, at: index),
                    blendMode: blendMode(at: index),
                    blurSize: int(.blur, at: index),
                    distance: int(.offset, at: index),
                    angle: angle(at: index)
                ))

            case EffectType.outerGlow:
                return .outerGlow(RenditionEffect.OuterGlow(
                    color: color(.color, at: index),
                    opacity: float(.opacity, at: index),
                    blendMode: blendMode(at: index),
                    blurSize: int(.blur, at: index),
                    spread: int(.spread, at: index)
                ))

            case EffectType.innerGlow:
                return .innerGlow(RenditionEffect.InnerGlow(
                    color: color(.color, at: index),
                    opacity: float(.opacity, at: index),
                    blendMode: blendMode(at: index),
                    blurSize: int(.blur, at: index)
                ))

            case EffectType.bevelEmboss:
                return .bevelEmboss(RenditionEffect.BevelEmboss(
                    style: RenditionEffect.BevelEmboss.Style(rawValue: UInt32(truncatingIfNeeded: int(.bevelStyle, at: index))) ?? .outer,
                    blurSize: int(.blur, at: index),
                    softenSize: int(.soften, at: index),
                    highlightColor: color(.color, at: index),
                    highlightOpacity: float(.opacity, at: index),
                    shadowColor: color(.color2, at: index),
                    shadowOpacity: float(.shadowOpacity, at: index)
                ))

            case EffectType.shapeOpacity:
                return .shapeOpacity(float(.opacity, at: index))

            case EffectType.outputOpacity:
                return .outputOpacity(float(.opacity, at: index))

            case EffectType.hueSaturation:
                return .hueSaturation(RenditionEffect.HueSaturation(
                    color: color(.color, at: index),
                    angle: angle(at: index),
                    width: Int16(truncatingIfNeeded: int(.offset, at: index)),
                    isTintable: int(.tintable, at: index) != 0
                ))

            case EffectType.extraShadow:
                return .extraShadow(RenditionEffect.ExtraShadow(
                    color: color(.color, at: index),
                    opacity: float(.opacity, at: index),
                    blurSize: int(.blur, at: index),
                    spread: int(.spread, at: index),
                    distance: int(.offset, at: index),
                    angle: angle(at: index)
                ))

            default:
                return .unsupported(type: type.fourCC ?? "\(type)")
        }
    }

    private func angle(at index: UInt64) -> Int16 {
        Int16(truncatingIfNeeded: int(.angle, at: index))
    }

    private func float(_ parameter: EffectParameter, at index: UInt64) -> Double {
        value(forParameter: parameter.rawValue, inEffectAt: index).floatValue
    }

    private func int(_ parameter: EffectParameter, at index: UInt64) -> UInt64 {
        value(forParameter: parameter.rawValue, inEffectAt: index).intValue
    }

    private func color(_ parameter: EffectParameter, at index: UInt64) -> CGColor? {
        let rgb = value(forParameter: parameter.rawValue, inEffectAt: index).colorValue
        return CGColor(
            srgbRed: CGFloat(rgb.r) / 255,
            green: CGFloat(rgb.g) / 255,
            blue: CGFloat(rgb.b) / 255,
            alpha: 1
        )
    }

    private func blendMode(at index: UInt64) -> RenditionEffect.BlendMode {
        .init(rawValue: UInt32(truncatingIfNeeded: int(.blendMode, at: index)))
    }

}


// MARK: - Building

extension Array where Element == RenditionEffect {

    func shapeEffectPreset(effectScale: Double) -> CUIShapeEffectPreset? {
        let preset = CUIShapeEffectPreset(effectScale: effectScale)

        for effect in self {
            if let component = effect.component {
                guard (try? component.updateLayerEffectPreset(preset)) != nil else { return nil }

                if let extra = effect.componentlessBlend {
                    let value = _csiEffectValue(intValue: UInt64(extra.blend.rawValue))
                    preset.append(value, forParameter: EffectParameter.blendMode.rawValue, withEffectType: extra.type)
                }

                continue
            }

            switch effect {
                case .colorOverlay(let fill):
                    let rgb = fill.color?.sRGBBytes ?? (0, 0, 0, 255)
                    preset.addColorFill(
                        withRed: rgb.red,
                        green: rgb.green,
                        blue: rgb.blue,
                        opacity: fill.opacity,
                        blendMode: fill.blendMode.rawValue,
                        tintable: fill.isTintable
                    )
                case .gradientOverlay(let gradient):
                    let top = gradient.topColor?.sRGBBytes ?? (0, 0, 0, 255)
                    let bottom = gradient.bottomColor?.sRGBBytes ?? (0, 0, 0, 255)
                    preset.addGradientFill(
                        withTopColorRed: top.red,
                        green: top.green,
                        blue: top.blue,
                        bottomColorRed: bottom.red,
                        green: bottom.green,
                        blue: bottom.blue,
                        opacity: gradient.opacity,
                        blendMode: gradient.blendMode.rawValue
                    )
                case .shapeOpacity(let opacity):
                    preset.addShapeOpacity(withOpacity: opacity)
                case .outputOpacity(let opacity):
                    preset.addOutputOpacity(withOpacity: opacity)
                case .extraShadow(let shadow):
                    let rgb = shadow.color?.sRGBBytes ?? (0, 0, 0, 255)
                    preset.addExtraShadow(
                        withColorRed: rgb.red,
                        green: rgb.green,
                        blue: rgb.blue,
                        opacity: shadow.opacity,
                        blur: Int32(truncatingIfNeeded: shadow.blurSize),
                        spread: Int32(truncatingIfNeeded: shadow.spread),
                        offset: Int32(truncatingIfNeeded: shadow.distance),
                        angle: Int32(shadow.angle)
                    )
                case .hueSaturation(let shift):
                    let rgb = shift.color?.sRGBBytes ?? (0, 0, 0, 255)
                    preset.addHueSaturation(
                        withColorRed: rgb.red,
                        green: rgb.green,
                        blue: rgb.blue,
                        angle: Int32(shift.angle),
                        width: Int32(shift.width),
                        tintable: shift.isTintable
                    )
                case .innerShadow(let shadow):
                    let rgb = shadow.color?.sRGBBytes ?? (0, 0, 0, 255)
                    preset.addInnerShadow(
                        withColorRed: rgb.red,
                        green: rgb.green,
                        blue: rgb.blue,
                        opacity: shadow.opacity,
                        blur: Int32(truncatingIfNeeded: shadow.blurSize),
                        offset: Int32(truncatingIfNeeded: shadow.distance),
                        angle: Int32(shadow.angle),
                        blendMode: shadow.blendMode.rawValue
                    )
                case .innerGlow(let glow):
                    let rgb = glow.color?.sRGBBytes ?? (0, 0, 0, 255)
                    preset.addInnerGlow(
                        withColorRed: rgb.red,
                        green: rgb.green,
                        blue: rgb.blue,
                        opacity: glow.opacity,
                        blur: Int32(truncatingIfNeeded: glow.blurSize),
                        blendMode: glow.blendMode.rawValue
                    )
                case .bevelEmboss(let bevel):
                    let highlight = bevel.highlightColor?.sRGBBytes ?? (0, 0, 0, 255)
                    let shadow = bevel.shadowColor?.sRGBBytes ?? (0, 0, 0, 255)
                    preset.addBevelEmboss(
                        withHighlightColorRed: highlight.red,
                        green: highlight.green,
                        blue: highlight.blue,
                        opacity: bevel.highlightOpacity,
                        shadowColorRed: shadow.red,
                        green: shadow.green,
                        blue: shadow.blue,
                        opacity: bevel.shadowOpacity,
                        blur: Int32(truncatingIfNeeded: bevel.blurSize),
                        soften: Int32(truncatingIfNeeded: bevel.softenSize),
                        bevelStyle: bevel.style.rawValue
                    )
                case .unsupported:
                    return nil
                case .dropShadow, .outerGlow:
                    break
            }
        }

        return preset
    }

}


extension RenditionEffect {

    fileprivate var component: CUIPSDLayerEffectComponent? {
        let component: CUIPSDLayerEffectComponent
        switch self {
            case .dropShadow(let settings):
                let dropShadow = CUIPSDLayerEffectDropShadow()
                dropShadow.color = settings.color.map { CUIColor(cgColor: $0) }
                dropShadow.opacity = settings.opacity
                dropShadow.blurSize = settings.blurSize
                dropShadow.spread = settings.spread
                dropShadow.distance = settings.distance
                dropShadow.angle = settings.angle
                component = dropShadow

            case .outerGlow(let settings):
                let outerGlow = CUIPSDLayerEffectOuterGlow()
                outerGlow.color = settings.color.map { CUIColor(cgColor: $0) }
                outerGlow.opacity = settings.opacity
                outerGlow.blurSize = settings.blurSize
                outerGlow.spread = settings.spread
                component = outerGlow

            case .bevelEmboss, .colorOverlay, .gradientOverlay, .extraShadow, .shapeOpacity, .outputOpacity,
                 .hueSaturation, .innerShadow, .innerGlow, .unsupported:
                return nil
        }

        // CoreUI's own preset builder skips a component left at the default visible=NO
        component.visible = true
        return component
    }

    fileprivate var componentlessBlend: (type: UInt32, blend: BlendMode)? {
        switch self {
            case .dropShadow(let settings) where settings.blendMode.rawValue != 0:
                return (EffectType.dropShadow, settings.blendMode)
            case .outerGlow(let settings) where settings.blendMode.rawValue != 0:
                return (EffectType.outerGlow, settings.blendMode)
            default:
                return nil
        }
    }

}


// MARK: - Preset Storage

private enum EffectType {

    static let colorFill = "Colr".fourCC
    static let gradientFill = "Grad".fourCC
    static let bevelEmboss = "Embs".fourCC
    static let shapeOpacity = "SOpc".fourCC
    static let outputOpacity = "Fade".fourCC
    static let hueSaturation = "HueS".fourCC
    static let extraShadow = "Xtra".fourCC
    static let dropShadow = "Drop".fourCC
    static let innerShadow = "inSh".fourCC
    static let outerGlow = "oGlw".fourCC
    static let innerGlow = "iGlw".fourCC

}


private enum EffectParameter: UInt32 {

    case color = 0
    case color2 = 1
    case opacity = 2
    case shadowOpacity = 3
    case blur = 4
    case offset = 5
    case angle = 6
    case blendMode = 7
    case soften = 8
    case spread = 9
    case tintable = 10
    case bevelStyle = 11

}
