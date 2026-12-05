import SwiftUI

public struct DefaultCustomTextFieldStyle: CustomTextFieldStyle {
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
