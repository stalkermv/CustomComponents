#if !os(tvOS)
import SwiftUI

public struct DefaultCustomStepperElementStyle: CustomStepperElementStyle {
    public func makeDecrement(configuration: CustomStepperElementConfiguration) -> some View {
        Button(action: configuration.onDecrement) {
            Image(systemName: "minus")
        }
    }

    public func makeIncrement(configuration: CustomStepperElementConfiguration) -> some View {
        Button(action: configuration.onIncrement) {
            Image(systemName: "plus")
        }
    }
}

#endif
