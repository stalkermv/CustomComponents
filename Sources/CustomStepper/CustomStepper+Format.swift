#if !os(tvOS)
import SwiftUI

// Initializers for floating-point values that are rounded through a format style
// after each step, so the stored value matches the one shown.

extension CustomStepper {

    /// Creates a stepper that changes a formatted value by a step.
    /// - Parameters:
    ///   - value: The value to change.
    ///   - step: The amount added or subtracted. Defaults to `1`.
    ///   - format: The format each new value is passed through.
    ///   - label: A view describing the stepper.
    ///   - onEditingChanged: Called with `true` when a button is pressed and with
    ///     `false` when the last pressed button is released.
    public init<F>(
        value: Binding<F.FormatInput>,
        step: F.FormatInput.Stride = 1,
        format: F,
        @ViewBuilder label: () -> Label,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where F: ParseableFormatStyle, F.FormatInput: BinaryFloatingPoint, F.FormatOutput == String {
        let onIncrement: () -> Void = {
            let newValue = value.wrappedValue.advanced(by: step)
            if let formattedValue = try? format.parseStrategy.parse(format.format(newValue)) {
                value.wrappedValue = formattedValue
            }
        }
        let onDecrement: () -> Void = {
            let newValue = value.wrappedValue.advanced(by: -step)
            if let formattedValue = try? format.parseStrategy.parse(format.format(newValue)) {
                value.wrappedValue = formattedValue
            }
        }
        self.init(
            label: label,
            onIncrement: { onIncrement },
            onDecrement: { onDecrement },
            onEditingChanged: onEditingChanged
        )
    }

    /// Creates a stepper that changes a formatted value by a step within bounds.
    /// - Parameters:
    ///   - value: The value to change.
    ///   - bounds: The values the stepper may reach.
    ///   - step: The amount added or subtracted. Defaults to `1`.
    ///   - format: The format each new value is passed through.
    ///   - label: A view describing the stepper.
    ///   - onEditingChanged: Called with `true` when a button is pressed and with
    ///     `false` when the last pressed button is released.
    public init<F>(
        value: Binding<F.FormatInput>,
        in bounds: ClosedRange<F.FormatInput>,
        step: F.FormatInput.Stride = 1,
        format: F,
        @ViewBuilder label: () -> Label,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where F : ParseableFormatStyle, F.FormatInput : BinaryFloatingPoint, F.FormatOutput == String {
        let onIncrement: () -> Void = {
            let newValue = value.wrappedValue.advanced(by: step)
            if let formattedValue = try? format.parseStrategy.parse(format.format(newValue)) {
                value.wrappedValue = max(min(formattedValue, bounds.upperBound), bounds.lowerBound)
            }
        }
        let onDecrement: () -> Void = {
            let newValue = value.wrappedValue.advanced(by: -step)
            if let formattedValue = try? format.parseStrategy.parse(format.format(newValue)) {
                value.wrappedValue = max(min(formattedValue, bounds.upperBound), bounds.lowerBound)
            }
        }
        self.init(
            label: label,
            onIncrement: {
                bounds.contains(value.wrappedValue.advanced(by: step)) ? onIncrement : nil
            },
            onDecrement: {
                bounds.contains(value.wrappedValue.advanced(by: -step)) ? onDecrement : nil
            },
            onEditingChanged: onEditingChanged
        )
    }
}

extension CustomStepper where Label == Text {

    /// Creates a stepper with a localized title that changes a formatted value.
    public init<F>(
        _ titleKey: LocalizedStringKey,
        value: Binding<F.FormatInput>,
        step: F.FormatInput.Stride = 1,
        format: F,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where F : ParseableFormatStyle, F.FormatInput : BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: value, step: step, format: format, label: { Text(titleKey) }, onEditingChanged: onEditingChanged)
    }

    /// Creates a stepper with a title that changes a formatted value.
    public init<S, F>(
        _ title: S,
        value: Binding<F.FormatInput>,
        step: F.FormatInput.Stride = 1,
        format: F,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where S : StringProtocol, F : ParseableFormatStyle, F.FormatInput : BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: value, step: step, format: format, label: { Text(title) }, onEditingChanged: onEditingChanged)
    }

    /// Creates a stepper with a localized title that changes a formatted value within bounds.
    public init<F>(
        _ titleKey: LocalizedStringKey,
        value: Binding<F.FormatInput>,
        in bounds: ClosedRange<F.FormatInput>,
        step: F.FormatInput.Stride = 1,
        format: F,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where F : ParseableFormatStyle, F.FormatInput : BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: value, in: bounds, step: step, format: format, label: { Text(titleKey) }, onEditingChanged: onEditingChanged)
    }

    /// Creates a stepper with a title that changes a formatted value within bounds.
    public init<S, F>(
        _ title: S,
        value: Binding<F.FormatInput>,
        in bounds: ClosedRange<F.FormatInput>,
        step: F.FormatInput.Stride = 1,
        format: F,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where S : StringProtocol, F : ParseableFormatStyle, F.FormatInput : BinaryFloatingPoint, F.FormatOutput == String {
        self.init(value: value, in: bounds, step: step, format: format, label: { Text(title) }, onEditingChanged: onEditingChanged)
    }
}
#endif
