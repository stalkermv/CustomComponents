#if os(macOS)
import SwiftUI
import Testing
import TestSupport
@testable import CustomStepper

@Suite("CustomStepper editing changes", .serialized, .timeLimit(.minutes(1)))
@MainActor
struct EditingTests {
    private static let decrement = CGPoint(x: 80, y: 60)
    private static let increment = CGPoint(x: 240, y: 60)

    private let model = EditingModel()

    private func mount(in bounds: ClosedRange<Double> = 0...10) async -> Hosting {
        let host = Hosting(
            CustomStepper(
                value: model.binding,
                in: bounds,
                step: 1,
                label: { Text("Value") },
                onEditingChanged: { model.changes.append($0) }
            )
            .customStepperStyle(HalvesStyle())
        )
        host.makeKey()
        // Let SwiftUI lay the buttons out before the first event arrives.
        try? await Task.sleep(for: .milliseconds(300))
        return host
    }

    @Test("A press reports the start and the end, and the value steps once")
    func press() async {
        let host = await mount()
        host.mouse(.leftMouseDown, at: Self.increment)
        #expect(await eventually { model.changes == [true] })
        host.mouse(.leftMouseUp, at: Self.increment)
        #expect(await eventually { model.changes == [true, false] })
        #expect(model.value == 6)
    }

    @Test("The decrement button reports as well")
    func decrement() async {
        let host = await mount()
        host.mouse(.leftMouseDown, at: Self.decrement)
        host.mouse(.leftMouseUp, at: Self.decrement)
        #expect(await eventually { model.changes == [true, false] })
        #expect(model.value == 4)
    }

    @Test("Holding a button keeps the edit open until it is released")
    func hold() async {
        let host = await mount()
        host.mouse(.leftMouseDown, at: Self.increment)
        #expect(await eventually { model.changes == [true] })
        try? await Task.sleep(for: .milliseconds(400))
        #expect(model.changes == [true])
        host.mouse(.leftMouseUp, at: Self.increment)
        #expect(await eventually { model.changes == [true, false] })
    }

    @Test("Releasing away from the button still ends the edit")
    func releaseElsewhere() async {
        let host = await mount()
        host.mouse(.leftMouseDown, at: Self.increment)
        #expect(await eventually { model.changes == [true] })
        host.mouse(.leftMouseDragged, at: CGPoint(x: 240, y: 1000))
        host.mouse(.leftMouseUp, at: CGPoint(x: 240, y: 1000))
        #expect(await eventually { model.changes == [true, false] })
        #expect(model.value == 5)
    }

    @Test("A button with nothing to do does not start an edit")
    func disabledButton() async {
        let host = await mount(in: 5...10)
        host.mouse(.leftMouseDown, at: Self.decrement)
        host.mouse(.leftMouseUp, at: Self.decrement)
        try? await Task.sleep(for: .milliseconds(300))
        #expect(model.changes.isEmpty)
        #expect(model.value == 5)
    }
}

@MainActor
private final class EditingModel {
    var value = 5.0
    var changes: [Bool] = []

    var binding: Binding<Double> {
        Binding(get: { self.value }, set: { self.value = $0 })
    }
}

/// Two buttons that fill the left and right half of the hosting window.
private struct HalvesStyle: CustomStepperStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 0) {
            configuration.decrement
            configuration.increment
        }
    }

    func makeDecrement(configuration: CustomStepperElementConfiguration) -> some View {
        Button(action: configuration.onDecrement) { Self.area }.buttonStyle(.plain)
    }

    func makeIncrement(configuration: CustomStepperElementConfiguration) -> some View {
        Button(action: configuration.onIncrement) { Self.area }.buttonStyle(.plain)
    }

    private static var area: some View {
        Color.clear.frame(width: 160, height: 120).contentShape(Rectangle())
    }
}
#endif
