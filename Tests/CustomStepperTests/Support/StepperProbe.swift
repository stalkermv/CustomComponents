#if !os(tvOS)
import SwiftUI
@testable import CustomStepper

/// What a stepper hands to its style.
@MainActor
final class StepperProbe {
    var configuration: CustomStepperConfiguration?
    var incrementEnabled: Bool?
    var decrementEnabled: Bool?

    /// Renders the stepper once with a style that records what it receives.
    func render(_ stepper: some View) {
        _ = ImageRenderer(content: stepper.customStepperStyle(RecordingStyle(probe: self))).cgImage
    }
}

private struct RecordingStyle: CustomStepperStyle {
    let probe: StepperProbe

    func makeBody(configuration: Configuration) -> some View {
        probe.configuration = configuration
        return VStack {
            configuration.label
            configuration.decrement
            configuration.increment
        }
    }

    func makeIncrement(configuration: CustomStepperElementConfiguration) -> some View {
        EnabledReader { probe.incrementEnabled = $0 }
    }

    func makeDecrement(configuration: CustomStepperElementConfiguration) -> some View {
        EnabledReader { probe.decrementEnabled = $0 }
    }
}

private struct EnabledReader: View {
    @Environment(\.isEnabled) private var isEnabled
    let report: (Bool) -> Void

    var body: some View {
        let _ = report(isEnabled)
        Color.clear.frame(width: 1, height: 1)
    }
}
#endif
