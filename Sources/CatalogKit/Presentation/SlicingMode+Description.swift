extension SlicingMode: CustomStringConvertible {

    public var description: String {
        switch self {
            case .onePartFixedSize: return "One Part (Fixed Size)"
            case .onePartTile: return "One Part (Tile)"
            case .onePartScale: return "One Part (Scale)"
            case .threePartHorizontalTile: return "Three Part Horizontal (Tile)"
            case .threePartHorizontalScale: return "Three Part Horizontal (Scale)"
            case .threePartHorizontalUniform: return "Three Part Horizontal (Uniform)"
            case .threePartVerticalTile: return "Three Part Vertical (Tile)"
            case .threePartVerticalScale: return "Three Part Vertical (Scale)"
            case .threePartVerticalUniform: return "Three Part Vertical (Uniform)"
            case .ninePartTile: return "Nine Part (Tile)"
            case .ninePartScale: return "Nine Part (Scale)"
            case .ninePartHorizontalUniformVerticalScale: return "Nine Part (H Uniform, V Scale)"
            case .ninePartHorizontalScaleVerticalUniform: return "Nine Part (H Scale, V Uniform)"
            case .ninePartEdgesOnly: return "Nine Part (Edges Only)"
            case .manyPart: return "Many Part"
            case .animationFilmstrip: return "Animation Filmstrip"
        }
    }

}
