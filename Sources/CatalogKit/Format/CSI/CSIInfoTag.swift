enum CSIInfoTag: UInt32, CaseIterable, Sendable {

    case slices = 1001
    case metrics = 1003
    case compositing = 1004
    case uti = 1005
    case orientation = 1006
    case bytesPerRow = 1007
    case externalLink = 1008
    case legacyLayerReferences = 1009
    case internalLink = 1010
    case alphaCroppedFrame = 1011
    case layerReferences = 1012
    case nameContent = 1013
    case texture = 1014
    case physicalSize = 1015
    case property = 1016
    case recognitionObject = 1017
    case glyphMetrics = 1018
    case glyphLayerInfo = 1019
    case layerLighting = 1020
    case layerSpecular = 1021
    case layerRefraction = 1022

}
