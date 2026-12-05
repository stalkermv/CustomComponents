import TestSupport
import Testing
@testable import AsyncButton

/// Observes how an action ended and holds it until released.
@MainActor
private final class Action {
    let started = Gate()
    let release = Gate()
    let finished = Gate()
    private(set) var wasCancelled = false

    var body: () async -> Void {
        { [self] in
            await started.open()
            await release.wait()
            wasCancelled = Task.isCancelled
            await finished.open()
        }
    }
}

@Suite("AsyncButton execution", .timeLimit(.minutes(1)))
@MainActor
struct AsyncButtonExecutionTests {
    private let delay = Duration.milliseconds(20)
    /// Long enough for the indicator delay to pass many times over.
    private let settle = Duration.milliseconds(300)

    private func makeExecution() -> AsyncButtonExecution {
        AsyncButtonExecution(indicatorDelay: delay)
    }

    /// Suspends until the published value of `isLoading` matches.
    private func wait(for execution: AsyncButtonExecution, isLoading: Bool) async {
        for await value in execution.$isLoading.values where value == isLoading {
            return
        }
    }

    /// Suspends until the run in flight has been cleared.
    private func waitForCompletion(of execution: AsyncButtonExecution) async {
        for await task in execution.$task.values where task == nil {
            return
        }
    }

    @Test("A long action shows the loading indicator until it returns")
    func loadingIndicator() async {
        let execution = makeExecution()
        let action = Action()

        execution.start(options: [], action.body)
        #expect(execution.task != nil)
        #expect(!execution.isLoading)

        await wait(for: execution, isLoading: true)
        await action.release.open()
        await waitForCompletion(of: execution)

        #expect(!execution.isLoading)
        #expect(!action.wasCancelled)
    }

    @Test("A hidden indicator never shows")
    func hiddenIndicator() async throws {
        let execution = makeExecution()
        let action = Action()

        execution.start(options: .loadingIndicatorHidden, action.body)
        await action.started.wait()
        try await Task.sleep(for: settle)

        #expect(!execution.isLoading)
        await action.release.open()
        await waitForCompletion(of: execution)
    }

    @Test("Starting again cancels the run in flight", arguments: [
        AsyncButtonOptions.enabledDuringExecution,
        [.enabledDuringExecution, .detachesTask],
    ])
    func restartCancels(options: AsyncButtonOptions) async {
        let execution = makeExecution()
        let first = Action()
        execution.start(options: options, first.body)
        await first.started.wait()

        execution.start(options: options) {}
        await first.release.open()
        await first.finished.wait()

        #expect(first.wasCancelled)
        await waitForCompletion(of: execution)
    }

    @Test("A superseded run does not turn the loading indicator on again", arguments: [false, true])
    func supersededRun(firstRunHasStarted: Bool) async throws {
        let execution = makeExecution()
        let first = Action()
        execution.start(options: .enabledDuringExecution, first.body)
        if firstRunHasStarted {
            await first.started.wait()
        }

        execution.start(options: .enabledDuringExecution) {}
        await waitForCompletion(of: execution)
        try await Task.sleep(for: settle)

        #expect(!execution.isLoading)
        await first.release.open()
    }

    @Test("The indicator stays on while a replacement run is still working")
    func restartWhileLoading() async {
        let execution = makeExecution()
        let first = Action()
        let second = Action()
        execution.start(options: .enabledDuringExecution, first.body)
        await wait(for: execution, isLoading: true)

        execution.start(options: .enabledDuringExecution, second.body)
        await first.release.open()
        await first.finished.wait()

        #expect(execution.isLoading)
        await second.release.open()
        await waitForCompletion(of: execution)
        #expect(!execution.isLoading)
    }

    @Test("Releasing the execution cancels its run unless the task is detached", arguments: [
        (options: AsyncButtonOptions(), cancelled: true),
        (options: AsyncButtonOptions.detachesTask, cancelled: false),
    ])
    func release(options: AsyncButtonOptions, cancelled: Bool) async {
        let action = Action()
        var execution: AsyncButtonExecution? = makeExecution()
        weak var released: AsyncButtonExecution?
        released = execution
        execution?.start(options: options, action.body)
        await action.started.wait()

        execution = nil
        #expect(released == nil)
        await action.release.open()
        await action.finished.wait()

        #expect(action.wasCancelled == cancelled)
    }
}
