import CCoreUI
import Foundation

extension CUIThemeGradient {

    var evaluator: CUIPSDGradientEvaluator? {
        value(forKey: "gradientEvaluator") as? CUIPSDGradientEvaluator
    }

}
