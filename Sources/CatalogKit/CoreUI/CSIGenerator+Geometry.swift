import CCoreUI
import CoreGraphics

extension CSIGenerator {

    func addSlices(_ slices: SlicesChunk) {
        for rect in slices.rects {
            addSliceRect(CGRect(x: Int(rect.x), y: Int(rect.y), width: Int(rect.width), height: Int(rect.height)))
        }
    }

    func addMetrics(_ metrics: MetricsChunk) {
        for entry in metrics.entries {
            addMetrics(_csiSlicingMetrics(
                edgeBottomLeft: CGSize(width: Int(entry.left), height: Int(entry.bottom)),
                edgeTopRight: CGSize(width: Int(entry.right), height: Int(entry.top)),
                imageSize: CGSize(width: Int(entry.width), height: Int(entry.height))
            ))
        }
    }

}
