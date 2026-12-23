import CQuartzCore
import QuartzCore

/// Receives a Mica player's changes to playback, speed and state.
public protocol MicaPlayerDelegate: AnyObject {
    func micaPlayerDidChange(_ player: MicaPlayer)
}


/// Plays the animations and states of a Mica archive's layer tree.
///
/// The player runs the layer's clock through its `speed`, `timeOffset` and `beginTime`, so nothing else should set them.
public final class MicaPlayer: NSObject {

    public weak var delegate: MicaPlayerDelegate?

    /// The playback rate, 1 being normal speed.
    public var speed: Float = 1 {
        didSet {
            if isPlaying {
                run(from: rootLayer.convertTime(CACurrentMediaTime(), from: nil))
            }
            else {
                delegate?.micaPlayerDidChange(self)
            }
        }
    }

    /// Whether there's anything to play: an animation on some layer, or states to move between.
    public let isAnimated: Bool

    private let rootLayer: CALayer
    private let controller: CAStateController

    /// The names of the states the archive defines, in order.
    public var stateNames: [String] { rootLayer.states?.map(\.name) ?? [] }

    /// The current state, or nil for the base state.
    public var stateName: String? { controller.state(of: rootLayer)?.name }

    public var isPlaying: Bool { rootLayer.speed != 0 }


    // MARK: - Lifecycle

    /// Creates a player for `rootLayer` and moves it to its initial state.
    public init(rootLayer: CALayer) {
        self.rootLayer = rootLayer
        controller = CAStateController(layer: rootLayer)
        isAnimated = rootLayer.states?.isEmpty == false || Self.hasAnimations(rootLayer)

        super.init()

        controller.delegate = self
        showInitialState()
    }

    private static func hasAnimations(_ layer: CALayer) -> Bool {
        if layer.animationKeys()?.isEmpty == false {
            return true
        }

        let children = (layer.sublayers ?? []) + [layer.mask].compactMap { $0 }

        return children.contains(where: hasAnimations)
    }


    // MARK: - Playback

    public func play() {
        guard !isPlaying else { return }

        run(from: rootLayer.timeOffset)
    }

    public func pause() {
        guard isPlaying else { return }

        freeze(at: rootLayer.convertTime(CACurrentMediaTime(), from: nil))
    }

    /// Freezes the clock at zero and returns to the initial state.
    public func stop() {
        freeze(at: 0)
        showInitialState()
    }

    private func run(from time: CFTimeInterval) {
        let parentTime = rootLayer.superlayer?.convertTime(CACurrentMediaTime(), from: nil)

        rootLayer.timeOffset = time
        rootLayer.beginTime = parentTime ?? CACurrentMediaTime()
        rootLayer.speed = speed

        delegate?.micaPlayerDidChange(self)
    }

    private func freeze(at time: CFTimeInterval) {
        // Chained states advance on wall-clock timers, which the frozen clock doesn't stop
        controller.cancelTimers()
        rootLayer.speed = 0
        rootLayer.timeOffset = time

        delegate?.micaPlayerDidChange(self)
    }


    // MARK: - States

    /// Moves to the state named, or to the base state for nil.
    ///
    /// Naming the current state rewinds it.
    public func setState(named name: String?) {
        // The controller ignores a move to the current state, so pass through the uncommitted base state.
        // Nothing on screen moves, the delay just restarts.
        if name == stateName {
            controller.setState(nil, of: rootLayer, transitionSpeed: 0)
        }

        move(to: name.flatMap { rootLayer.state(withName: $0) }, animated: isPlaying)
    }

    private func showInitialState() {
        move(to: rootLayer.states?.first(where: \.isInitial), animated: false)
    }

    private func move(to state: CAState?, animated: Bool) {
        // Only a move to the base state drops a transition still in flight
        if !animated {
            controller.setState(nil, of: rootLayer, transitionSpeed: 0)
        }

        controller.setState(state, of: rootLayer, transitionSpeed: animated ? 1 : 0)
    }

}


// MARK: - CAStateControllerDelegate

extension MicaPlayer: CAStateControllerDelegate {
    public func stateController(_ controller: CAStateController, didSetStateOf layer: CALayer) {
        delegate?.micaPlayerDidChange(self)
    }
}
