#if !os(tvOS)
import SwiftUI

/// A stylable control that performs increment and decrement actions.
///
/// Bind it to a value, optionally within bounds or through a format style, or
/// supply your own actions. A button is disabled when it has nothing to do.
/// `CustomStepper` is not available on tvOS.
///
/// ```swift
/// CustomStepper("Quantity", value: $quantity, in: 1...10)
///
/// CustomStepper {
///     Text("Page \(page)")
/// } onIncrement: {
///     { page += 1 }
/// } onDecrement: {
///     page > 1 ? { page -= 1 } : nil
/// }
/// ```
///
/// Replace the whole control with ``CustomStepperStyle``, or only its buttons
/// with ``CustomStepperElementStyle``.
@available(iOS 13.0, macOS 10.15, watchOS 9.0, *)
@available(tvOS, unavailable)
@MainActor public struct CustomStepper<Label> : View
where Label : View {

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.customStepperStyle) private var style
    @Environment(\.customStepperElementStyle) private var elementStyle

    @State private var presses = 0

    private let label: Label
    private let onIncrement: () -> ((() -> Void)?)
    private let onDecrement: () -> ((() -> Void)?)
    private let onEditingChanged: (Bool) -> Void

    /// Creates a stepper from your own actions.
    /// - Parameters:
    ///   - label: A view describing the stepper.
    ///   - onIncrement: Returns the increment action, or `nil` to disable the button.
    ///   - onDecrement: Returns the decrement action, or `nil` to disable the button.
    ///   - onEditingChanged: Called with `true` when a button is pressed and with
    ///     `false` when the last pressed button is released.
    public init(
        @ViewBuilder label: () -> Label,
        onIncrement: @escaping () -> ((() -> Void)?),
        onDecrement: @escaping () -> ((() -> Void)?),
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.label = label()
        self.onIncrement = onIncrement
        self.onDecrement = onDecrement
        self.onEditingChanged = onEditingChanged
    }

    /// Counts the buttons held down and reports when the first goes down and the last comes up.
    private func trackPress(_ began: Bool) {
        let before = presses
        presses += began ? 1 : -1
        if before == 0, presses == 1 {
            onEditingChanged(true)
        } else if before == 1, presses == 0 {
            onEditingChanged(false)
        }
    }

    @MainActor public var body: some View {

        let resolvedOnIncrement = onIncrement()
        let resolvedOnDecrement = onDecrement()

        let elementConfiguration = CustomStepperElementConfiguration(
            onIncrement: resolvedOnIncrement ?? {},
            onDecrement: resolvedOnDecrement ?? {}
        )

        let decrement = (elementStyle ?? style).makeDecrement(configuration: elementConfiguration)
            .disabled(resolvedOnDecrement == nil)
            .reportingStepperPresses(isActive: resolvedOnDecrement != nil, trackPress)

        let increment = (elementStyle ?? style).makeIncrement(configuration: elementConfiguration)
            .disabled(resolvedOnIncrement == nil)
            .reportingStepperPresses(isActive: resolvedOnIncrement != nil, trackPress)

        let configuration = CustomStepperConfiguration(
            label: .init(body: .init(label)),
            onIncrement: resolvedOnIncrement ?? {},
            onDecrement: resolvedOnDecrement ?? {},
            decrement: .init(body: .init(decrement)),
            increment: .init(body: .init(increment))
        )

        let view = style.resolve(configuration)
        AnyView(view)
    }
}

private struct CustomStepperResolver<Style>: View
where Style: CustomStepperStyle {
    let style: Style
    let configuration: CustomStepperConfiguration

    var body: some View {
        style.makeBody(configuration: configuration)
    }
}

extension CustomStepperStyle {
    @MainActor func resolve(_ configuration: CustomStepperConfiguration) -> some View {
        CustomStepperResolver(style: self, configuration: configuration)
    }
}

private struct PreviewStepperStyle: CustomStepperStyle {
    @Environment(\.lineLimit) private var lineLimit
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.decrement
            VStack {
                configuration.label
                Text("Line limit: \(String(describing: lineLimit))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            configuration.increment
        }
        .padding()
        .background(Color.gray)
    }

    func makeIncrement(configuration: CustomStepperElementConfiguration) -> some View {
        Button(action: configuration.onIncrement) {
            Image(systemName: "plus")
                .imageScale(.large)
                .foregroundStyle(.purple)
        }
    }

    func makeDecrement(configuration: CustomStepperElementConfiguration) -> some View {
        Button(action: configuration.onDecrement) {
            Image(systemName: "minus")
        }
        .clipShape(.circle)
    }
}

private struct PreviewView: View {
    @State private var value = 0

    private let step = 1

    var body: some View {
        VStack {
            CustomStepper("Value is \(value)", value: $value, step: step)
            .customStepperStyle(PreviewStepperStyle())

            CustomStepper(value: $value, in: 0...10, step: step) {
                Text("Value is \(value)")
            }
        }
        .environment(\.lineLimit, 20)
    }
}

#Preview {
    PreviewView()
}

#endif
