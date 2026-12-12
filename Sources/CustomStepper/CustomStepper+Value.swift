#if !os(tvOS)
import SwiftUI

// Initializers that move a `Strideable` value by a step, and title initializers
// for custom actions. A button is disabled when its action is `nil`, or when its
// step would leave the bounds.

extension CustomStepper {

    /// Creates a stepper that changes a value by a step.
    /// - Parameters:
    ///   - value: The value to change.
    ///   - step: The amount added or subtracted. Defaults to `1`.
    ///   - label: A view describing the stepper.
    ///   - onEditingChanged: Called with `true` when a button is pressed and with
    ///     `false` when the last pressed button is released.
    public init<V>(
        value: Binding<V>,
        step: V.Stride = 1,
        @ViewBuilder label: () -> Label,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where V : Strideable {
        let onIncrement = {
            value.wrappedValue = value.wrappedValue.advanced(by: step)
        }
        let onDecrement = {
            value.wrappedValue = value.wrappedValue.advanced(by: -step)
        }
        self.init(
            label: label,
            onIncrement: { onIncrement },
            onDecrement: { onDecrement },
            onEditingChanged: onEditingChanged
        )
    }

    /// Creates a stepper that changes a value by a step within bounds.
    /// - Parameters:
    ///   - value: The value to change.
    ///   - bounds: The values the stepper may reach.
    ///   - step: The amount added or subtracted. Defaults to `1`.
    ///   - label: A view describing the stepper.
    ///   - onEditingChanged: Called with `true` when a button is pressed and with
    ///     `false` when the last pressed button is released.
    public init<V>(
        value: Binding<V>,
        in bounds: ClosedRange<V>,
        step: V.Stride = 1,
        @ViewBuilder label: () -> Label,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where V : Strideable {
        let onIncrement: () -> Void = {
            value.wrappedValue = min(value.wrappedValue.advanced(by: step), bounds.upperBound)
        }
        let onDecrement: () -> Void = {
            value.wrappedValue = max(value.wrappedValue.advanced(by: -step), bounds.lowerBound)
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

    /// Creates a stepper with a localized title that runs your own actions.
    public init(
        _ titleKey: LocalizedStringKey,
        onIncrement: (() -> Void)?,
        onDecrement: (() -> Void)?,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            label: { Text(titleKey) },
            onIncrement: { onIncrement },
            onDecrement: { onDecrement },
            onEditingChanged: onEditingChanged
        )
    }

    /// Creates a stepper with a title that runs your own actions.
    public init<S>(
        _ title: S,
        onIncrement: (() -> Void)?,
        onDecrement: (() -> Void)?,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where S : StringProtocol {
        self.init(
            label: { Text(title) },
            onIncrement: { onIncrement },
            onDecrement: { onDecrement },
            onEditingChanged: onEditingChanged
        )
    }

    /// Creates a stepper with a localized title that changes a value by a step.
    public init<V>(
        _ titleKey: LocalizedStringKey,
        value: Binding<V>,
        step: V.Stride = 1,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where V : Strideable {
        self.init(value: value, step: step, label: { Text(titleKey) }, onEditingChanged: onEditingChanged)
    }

    /// Creates a stepper with a title that changes a value by a step.
    public init<S, V>(
        _ title: S,
        value: Binding<V>,
        step: V.Stride = 1,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where S : StringProtocol, V : Strideable {
        self.init(value: value, step: step, label: { Text(title) }, onEditingChanged: onEditingChanged)
    }

    /// Creates a stepper with a localized title that changes a value within bounds.
    public init<V>(
        _ titleKey: LocalizedStringKey,
        value: Binding<V>,
        in bounds: ClosedRange<V>,
        step: V.Stride = 1,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where V : Strideable {
        self.init(value: value, in: bounds, step: step, label: { Text(titleKey) }, onEditingChanged: onEditingChanged)
    }

    /// Creates a stepper with a title that changes a value within bounds.
    public init<S, V>(
        _ title: S,
        value: Binding<V>,
        in bounds: ClosedRange<V>,
        step: V.Stride = 1,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) where S : StringProtocol, V : Strideable {
        self.init(value: value, in: bounds, step: step, label: { Text(title) }, onEditingChanged: onEditingChanged)
    }
}
#endif
