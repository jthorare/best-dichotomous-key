// FieldkeyMockupsApp.swift — mockup host. Launch with `-screen <id>` to open one screen directly
// (see ScreenCatalog.swift for ids); with no argument it opens a debug menu of all screens.
#if os(iOS)
import SwiftUI

@main
struct FieldkeyMockupsApp: App {
    init() { FKFonts.register() }
    var body: some Scene {
        WindowGroup { RootSwitcher() }
    }
}

struct RootSwitcher: View {
    private let requested: MockScreen? = {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return ScreenCatalog.find(args[i + 1])
    }()

    var body: some View {
        if let s = requested {
            CatalogScreenView(screen: s).preferredColorScheme(s.scheme)
        } else {
            DebugMenu()
        }
    }
}

struct DebugMenu: View {
    var body: some View {
        NavigationStack {
            List(ScreenCatalog.all) { s in
                NavigationLink(s.title) {
                    CatalogScreenView(screen: s)
                        .toolbar(.hidden, for: .navigationBar)
                        .preferredColorScheme(s.scheme)
                }
            }
            .navigationTitle("Fieldkey mockups")
        }
    }
}
#endif
