import Combine
import SwiftUI

@MainActor final class AsyncButtonExecution: ObservableObject {
    @Published private(set) var task: Task<Void, Error>?
    @Published private(set) var isLoading = false

    private let indicatorDelay: Duration
    /// Cancels the latest run when this object is released, unless the run is detached.
    private var cancelOnRelease: AnyCancellable?

    init(indicatorDelay: Duration = .milliseconds(200)) {
        self.indicatorDelay = indicatorDelay
    }

    func start(options: AsyncButtonOptions, _ action: @escaping () async -> Void) {
        task?.cancel()
        let delay = indicatorDelay
        let newTask = Task { [weak self] in
            let indicator = Task { [weak self] in
                try await Task.sleep(for: delay)
                if !options.contains(.loadingIndicatorHidden) {
                    self?.isLoading = true
                }
            }

            // A cancelled run must not show the indicator, even while its action
            // is still returning.
            await withTaskCancellationHandler {
                await action()
            } onCancel: {
                indicator.cancel()
            }
            indicator.cancel()

            try Task.checkCancellation()

            self?.isLoading = false
            self?.task = nil
        }
        task = newTask
        cancelOnRelease = options.contains(.detachesTask) ? nil : AnyCancellable { newTask.cancel() }
    }
}
