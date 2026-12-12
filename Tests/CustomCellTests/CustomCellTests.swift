import SwiftUI
import Testing
@testable import CustomCell

@MainActor
private final class Probe {
    var shown: Set<String> = []
}

private struct ProbeStyle: CustomCellStyle {
    let probe: Probe

    func makeBody(configuration: Configuration) -> some View {
        probe.shown.insert("style")
        return HStack {
            configuration.image
            configuration.label
            configuration.secondaryLabel
            configuration.accessory
        }
    }
}

private struct Part: View {
    let name: String
    let probe: Probe

    var body: some View {
        let _ = probe.shown.insert(name)
        Text(name)
    }
}

@Suite("CustomCell")
@MainActor
struct CustomCellTests {
    private let probe = Probe()

    private func render(_ cell: some View) {
        _ = ImageRenderer(content: cell.customCellStyle(ProbeStyle(probe: probe))).cgImage
    }

    @Test("The environment style receives every slot")
    func slots() {
        render(CustomCell {
            Part(name: "content", probe: probe)
        } secondary: {
            Part(name: "secondary", probe: probe)
        } image: {
            Part(name: "image", probe: probe)
        } accessory: {
            Part(name: "accessory", probe: probe)
        })

        #expect(probe.shown == ["style", "content", "secondary", "image", "accessory"])
    }

    @Test("Only the content is required")
    func contentOnly() {
        render(CustomCell { Part(name: "content", probe: probe) })

        #expect(probe.shown == ["style", "content"])
    }

    @Test("The default style lays out a cell")
    func defaultStyle() throws {
        let renderer = ImageRenderer(content: CustomCell { Color.red.frame(width: 30, height: 12) }.frame(width: 100))
        renderer.scale = 1

        let image = try #require(renderer.cgImage)

        #expect(image.width == 100)
        #expect(image.height == 12)
    }
}
