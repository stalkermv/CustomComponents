#if !os(tvOS)
import SwiftUI
@testable import CustomStepper

/// Every public initializer that steps a bound value.
enum StepperVariant: String, CaseIterable, Sendable {
    case label, titleKey, title
    case formattedLabel, formattedTitleKey, formattedTitle

    private var format: FloatingPointFormatStyle<Double> {
        .number.locale(Locale(identifier: "en_US_POSIX"))
    }

    @MainActor
    func make(value: Binding<Double>, step: Double) -> AnyView {
        let title = "Value"
        let key: LocalizedStringKey = "Value"
        return switch self {
        case .label:
            AnyView(CustomStepper(value: value, step: step) { Text(title) })
        case .titleKey:
            AnyView(CustomStepper(key, value: value, step: step))
        case .title:
            AnyView(CustomStepper(title, value: value, step: step))
        case .formattedLabel:
            AnyView(CustomStepper(value: value, step: step, format: format) { Text(title) })
        case .formattedTitleKey:
            AnyView(CustomStepper(key, value: value, step: step, format: format))
        case .formattedTitle:
            AnyView(CustomStepper(title, value: value, step: step, format: format))
        }
    }

    @MainActor
    func make(value: Binding<Double>, in bounds: ClosedRange<Double>, step: Double) -> AnyView {
        let title = "Value"
        let key: LocalizedStringKey = "Value"
        return switch self {
        case .label:
            AnyView(CustomStepper(value: value, in: bounds, step: step) { Text(title) })
        case .titleKey:
            AnyView(CustomStepper(key, value: value, in: bounds, step: step))
        case .title:
            AnyView(CustomStepper(title, value: value, in: bounds, step: step))
        case .formattedLabel:
            AnyView(CustomStepper(value: value, in: bounds, step: step, format: format) { Text(title) })
        case .formattedTitleKey:
            AnyView(CustomStepper(key, value: value, in: bounds, step: step, format: format))
        case .formattedTitle:
            AnyView(CustomStepper(title, value: value, in: bounds, step: step, format: format))
        }
    }
}
#endif
