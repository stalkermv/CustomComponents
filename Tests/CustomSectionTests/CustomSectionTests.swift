#if os(macOS)
import SwiftUI
import TestSupport
import Testing
@testable import CustomSection

@MainActor
private final class Probe {
    var shown: Set<String> = []
}

private struct ProbeStyle: CustomSectionStyle {
    let probe: Probe

    func makeBody(configuration: Configuration) -> some View {
        VStack {
            configuration.header
            configuration.content
            configuration.footer
        }
        .onAppear { probe.shown.insert("style") }
    }
}

private struct Part: View {
    let name: String
    let probe: Probe

    var body: some View {
        Text(name).onAppear { probe.shown.insert(name) }
    }
}

@Suite("CustomSection")
@MainActor
struct CustomSectionTests {
    private let probe = Probe()

    @Test("The environment style renders the header, content and footer")
    func styled() async {
        let hosting = Hosting(
            CustomSection {
                Part(name: "content", probe: probe)
            } header: {
                Part(name: "header", probe: probe)
            } footer: {
                Part(name: "footer", probe: probe)
            }
            .customSectionStyle(ProbeStyle(probe: probe))
        )
        defer { _ = hosting }

        #expect(await eventually { probe.shown == ["style", "header", "content", "footer"] })
    }

    @Test("A section may leave out the header and footer")
    func contentOnly() async {
        let hosting = Hosting(
            CustomSection {
                Part(name: "content", probe: probe)
            }
            .customSectionStyle(ProbeStyle(probe: probe))
        )
        defer { _ = hosting }

        #expect(await eventually { probe.shown == ["style", "content"] })
    }
}
#endif
