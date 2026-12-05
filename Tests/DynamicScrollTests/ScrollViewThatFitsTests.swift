#if os(macOS)
import SwiftUI
import TestSupport
import Testing
@testable import DynamicScroll

@MainActor
private final class Measured {
    var height: CGFloat = -1
    var contentTop: CGFloat = -1
    var fade: ScrollEdgeFade?
}

private struct Block: View {
    let contentHeight: CGFloat
    let maxHeight: CGFloat
    let pinsToBottom: Bool
    let measured: Measured

    var body: some View {
        VStack {
            Color.red
                .frame(width: 50, height: contentHeight)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named("block")).minY } action: {
                    measured.contentTop = $0
                }
                .scrollHeightLimit(maxHeight, pinsToBottom: pinsToBottom)
                .coordinateSpace(.named("block"))
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { measured.height = $0 }
            Spacer(minLength: 0)
        }
    }
}

private struct FadeReader: View {
    @Environment(\.scrollEdgeFade) private var fade
    let measured: Measured

    var body: some View {
        let _ = measured.fade = fade
        Color.clear
    }
}

@Suite("ScrollViewThatFits", .serialized)
@MainActor
struct ScrollViewThatFitsTests {
    private let measured = Measured()

    @Test("The view is as tall as its content up to the limit", arguments: [
        (content: CGFloat(40), height: CGFloat(40)),
        (content: CGFloat(60), height: CGFloat(60)),
        (content: CGFloat(300), height: CGFloat(60)),
    ])
    func height(content: CGFloat, height: CGFloat) async {
        let hosting = Hosting(Block(contentHeight: content, maxHeight: 60, pinsToBottom: false, measured: measured))
        defer { _ = hosting }

        #expect(await eventually { measured.height == height })
        #expect(await eventually { measured.contentTop == 0 })
    }

    @Test("Pinned to the bottom, overflowing content shows its end")
    func pinnedToBottom() async {
        let hosting = Hosting(Block(contentHeight: 300, maxHeight: 60, pinsToBottom: true, measured: measured))
        defer { _ = hosting }

        #expect(await eventually { measured.contentTop == -240 })
    }

    @Test("The fade modifiers change only their own setting")
    func fadeSettings() async {
        let hosting = Hosting(
            FadeReader(measured: measured)
                .scrollEdgeFade(false)
                .scrollEdgeFade(edges: .bottom)
        )
        defer { _ = hosting }

        #expect(await eventually { measured.fade == ScrollEdgeFade(isEnabled: false, edges: .bottom) })
    }
}
#endif
