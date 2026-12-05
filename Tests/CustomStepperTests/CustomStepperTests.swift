#if !os(tvOS)
import SwiftUI
import Testing
@testable import CustomStepper

@MainActor
private final class Model {
    var value: Double

    init(_ value: Double) {
        self.value = value
    }

    var binding: Binding<Double> {
        Binding(get: { self.value }, set: { self.value = $0 })
    }
}

@Suite("CustomStepper")
@MainActor
struct CustomStepperTests {
    private let probe = StepperProbe()

    @Test("Each button moves the value by the step", arguments: StepperVariant.allCases)
    func unbounded(variant: StepperVariant) throws {
        let model = Model(5)
        probe.render(variant.make(value: model.binding, step: 2))
        let configuration = try #require(probe.configuration)

        configuration.onIncrement()
        #expect(model.value == 7)
        configuration.onDecrement()
        #expect(model.value == 5)
        #expect(probe.incrementEnabled == true)
        #expect(probe.decrementEnabled == true)
    }

    @Test("A button is disabled when its step would leave the bounds", arguments: StepperVariant.allCases)
    func bounds(variant: StepperVariant) throws {
        for (start, increment, decrement) in [(7.0, true, true), (9.0, false, true), (1.0, true, false)] {
            let model = Model(start)

            probe.render(variant.make(value: model.binding, in: 0...10, step: 3))
            let configuration = try #require(probe.configuration)

            #expect(probe.incrementEnabled == increment)
            #expect(probe.decrementEnabled == decrement)
            configuration.onIncrement()
            #expect(model.value == (increment ? start + 3 : start))
        }
    }

    @Test("Closure initializers run the closure and disable the side without one")
    func closures() throws {
        var increments = 0
        let title = "Value"
        let key: LocalizedStringKey = "Value"
        let steppers = [
            AnyView(CustomStepper(key, onIncrement: { increments += 1 }, onDecrement: nil)),
            AnyView(CustomStepper(title, onIncrement: { increments += 1 }, onDecrement: nil)),
            AnyView(CustomStepper(label: { Text(title) }, onIncrement: { { increments += 1 } }, onDecrement: { nil })),
        ]

        for stepper in steppers {
            probe.render(stepper)
            try #require(probe.configuration).onIncrement()

            #expect(probe.incrementEnabled == true)
            #expect(probe.decrementEnabled == false)
        }
        #expect(increments == 3)
    }
}
#endif
