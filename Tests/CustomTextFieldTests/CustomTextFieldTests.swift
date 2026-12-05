#if os(macOS)
import Observation
import SwiftUI
import TestSupport
import Testing
@testable import CustomTextField

/// What a style sees of the field it renders.
@MainActor
private final class Probe {
    var text: Binding<String>?
    var error: (any Error)?
}

private struct ProbeStyle: CustomTextFieldStyle {
    let probe: Probe

    func makeBody(configuration: Configuration) -> some View {
        ProbeView(probe: probe, text: configuration.$text)
    }

    private struct ProbeView: View {
        let probe: Probe
        @Binding var text: String
        @Environment(\.customTextFieldParseError) private var error

        var body: some View {
            let _ = probe.text = $text
            let _ = probe.error = error
            Text(text)
        }
    }
}

@MainActor @Observable
private final class Model {
    var amount: Int?

    init(amount: Int?) {
        self.amount = amount
    }
}

private struct Field: View {
    @Bindable var model: Model
    let probe: Probe

    var body: some View {
        CustomTextField("Amount", value: $model.amount, format: .number)
            .customTextFieldStyle(ProbeStyle(probe: probe))
    }
}

@Suite("CustomTextField parsing", .serialized)
@MainActor
struct CustomTextFieldTests {
    private let model = Model(amount: 5)
    private let probe = Probe()

    private func host(_ behavior: ParseBehavior) async throws -> (Hosting, Binding<String>) {
        let hosting = Hosting(Field(model: model, probe: probe).parseBehavior(behavior))
        #expect(await eventually { probe.text?.wrappedValue == "5" })
        return (hosting, try #require(probe.text))
    }

    @Test("Strict parsing updates the value, and clears it with an error on bad input")
    func strict() async throws {
        let (hosting, text) = try await host(.strict)
        defer { _ = hosting }

        text.wrappedValue = "12"
        #expect(model.amount == 12)

        text.wrappedValue = "abc"
        #expect(model.amount == nil)
        #expect(await eventually { probe.error != nil })

        text.wrappedValue = "7"
        #expect(model.amount == 7)
        #expect(await eventually { probe.error == nil })
    }

    @Test("Lenient parsing keeps the last good value and the raw text on bad input")
    func lenient() async throws {
        let (hosting, text) = try await host(.lenient.debounced(.milliseconds(20)))
        defer { _ = hosting }

        text.wrappedValue = "12"
        text.wrappedValue = "abc"

        #expect(model.amount == 12)
        #expect(await eventually { probe.error != nil })
        #expect(probe.text?.wrappedValue == "abc")
    }

    @Test("A value changed from outside replaces the text and clears the error")
    func externalChange() async throws {
        let (hosting, text) = try await host(.lenient.debounced(.milliseconds(20)))
        defer { _ = hosting }
        text.wrappedValue = "abc"
        #expect(await eventually { probe.error != nil })

        model.amount = 40

        #expect(await eventually { probe.text?.wrappedValue == "40" })
        #expect(await eventually { probe.error == nil })
    }
}
#endif
