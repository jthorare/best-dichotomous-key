// ScreenCatalog.swift — every mockup screen, keyed by the id used in `-screen <id>` and in shot file names.
import SwiftUI

struct MockScreen: Identifiable {
    let id: String          // e.g. "03-couplet"
    let title: String
    var scheme: ColorScheme = .light
    var typeSize: DynamicTypeSize = .large
    let make: () -> AnyView
}

enum ScreenCatalog {
    static let all: [MockScreen] = [
        .init(id: "01-home", title: "Home: nearest region + every region") { AnyView(HomeRegionScreen()) },
        .init(id: "02-groups", title: "Group chooser") { AnyView(GroupChooserScreen()) },
        .init(id: "03-couplet", title: "Couplet step") { AnyView(CoupletScreen()) },
        .init(id: "03-couplet-dark", title: "Couplet step, dark", scheme: .dark) { AnyView(CoupletScreen()) },
        .init(id: "03-couplet-ax3", title: "Couplet step, AX3 text", typeSize: .accessibility3) { AnyView(CoupletScreen()) },
        .init(id: "03c-couplet-undo", title: "Couplet: just chosen, undo toast") { AnyView(CoupletScreen(chosen: "4b")) },
        .init(id: "03d-national-fallback", title: "Couplet: national key fallback (Violets)") {
            AnyView(CoupletScreen(couplet: Mock.violetCouplet))
        },
        .init(id: "03b-couplet-more", title: "Couplet: More (plain words, report)") {
            AnyView(SheetHost { CoupletScreen(plainWords: true) } sheet: { CoupletMoreSheet() })
        },
        .init(id: "04-glossary", title: "Glossary sheet (medium detent)") {
            AnyView(SheetHost { CoupletScreen() } sheet: { GlossarySheet() })
        },
        .init(id: "05-cant-tell", title: "I can't tell helper") {
            AnyView(SheetHost(large: true) { CoupletScreen() } sheet: { CantTellSheet() })
        },
        .init(id: "05b-neither-fits", title: "Neither fits helper") {
            AnyView(SheetHost(large: true) { CoupletScreen() } sheet: { CantTellSheet(neitherFits: true) })
        },
        .init(id: "06a-camera", title: "Photo help: camera") { AnyView(CameraScreen()) },
        .init(id: "06b-shortlist", title: "Photo help: shortlist + Key it out") { AnyView(ShortlistScreen()) },
        .init(id: "07-species", title: "Species page + Confirm it") { AnyView(SpeciesScreen()) },
        .init(id: "07b-provenance", title: "Species: how this key was made") {
            AnyView(SheetHost(large: true) { SpeciesScreen() } sheet: { ProvenanceSheet() })
        },
        .init(id: "08-offline", title: "Offline regions") { AnyView(OfflineScreen()) },
    ]

    static func find(_ id: String) -> MockScreen? { all.first { $0.id == id } }
}

/// Shows one catalog screen with its colour scheme and text size applied.
struct CatalogScreenView: View {
    let screen: MockScreen
    var body: some View {
        screen.make()
            .fieldkeyTheme()
            .environment(\.colorScheme, screen.scheme)
            .dynamicTypeSize(screen.typeSize)
    }
}
