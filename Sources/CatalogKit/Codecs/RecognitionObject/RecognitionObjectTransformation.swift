import Foundation
import simd

/// Where a scanned `.arobject`'s origin sits in the frame ARKit matches it in, as a 4×4 matrix.
///
/// The matrix combines the object's authored rotation and translation.
/// ``translation`` reads the translation out, and the rotation is only recoverable from the basis vectors.
/// `assetutil` prints it as "Transformation".
public struct RecognitionObjectTransformation: Hashable, Sendable, CustomStringConvertible {

    /// The four columns as the record stores them: three basis vectors, then the translation.
    ///
    /// Always four entries.
    public var columns: [SIMD4<Float>]

    /// Where the object's origin sits, in meters.
    public var translation: SIMD3<Float> {
        get { SIMD3(columns[3].x, columns[3].y, columns[3].z) }
        set { columns[3] = SIMD4(newValue.x, newValue.y, newValue.z, columns[3].w) }
    }

    /// The same value as `simd`'s own type, for arithmetic.
    public var matrix: simd_float4x4 {
        get { simd_float4x4(columns[0], columns[1], columns[2], columns[3]) }
        set { columns = [newValue.columns.0, newValue.columns.1, newValue.columns.2, newValue.columns.3] }
    }

    /// An object sitting at the origin, unrotated.
    public static let identity = RecognitionObjectTransformation(matrix: matrix_identity_float4x4)

    /// Wraps `matrix`, column by column.
    public init(matrix: simd_float4x4) {
        columns = [matrix.columns.0, matrix.columns.1, matrix.columns.2, matrix.columns.3]
    }

    /// Wraps `columns`: three basis vectors, then the translation.
    ///
    /// Fails for any other count than four.
    public init?(columns: [SIMD4<Float>]) {
        guard columns.count == 4 else { return nil }

        self.columns = columns
    }

    public var description: String {
        columns.map { "(\($0.x), \($0.y), \($0.z), \($0.w))" }.joined(separator: " ")
    }

}
