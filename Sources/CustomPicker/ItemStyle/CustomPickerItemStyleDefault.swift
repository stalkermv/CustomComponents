import SwiftUI

struct CustomPickerItemStyleDefault: CustomPickerItemStyle {
    func makeItem(configuration: ItemConfiguration) -> some View {
        configuration.label
    }
}