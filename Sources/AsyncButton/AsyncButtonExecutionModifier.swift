import SwiftUI

struct AsyncButtonExecutionModifier: ViewModifier {
    let executionID: UUID?
    let options: AsyncButtonOptions
    @Binding var isDisabled: Bool
    let action: () async -> Void

    @StateObject private var execution = AsyncButtonExecution()

    func body(content: Content) -> some View {
        content.onChange(of: executionID) { _, newValue in
            if newValue != nil {
                performAction()
            }
        }
        .onChange(of: execution.task) { _, newTask in
            if newTask != nil, !options.contains(.enabledDuringExecution) {
                isDisabled = true
            } else {
                isDisabled = false
            }
        }
        .environment(\.isLoading, execution.isLoading)
    }

    private func performAction() {
        execution.start(options: options, action)
    }
}
