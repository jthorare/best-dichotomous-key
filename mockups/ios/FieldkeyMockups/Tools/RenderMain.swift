// RenderMain.swift — macOS fallback renderer (no Xcode needed): draws every ScreenCatalog screen with
// SwiftUI ImageRenderer at iPhone 16 size (393 x 852 pt, @3x) and writes PNGs.
// Used only when the iOS simulator is unavailable; see README.
import SwiftUI
import AppKit

struct PhoneFrame: View {
    let screen: MockScreen
    let top: CGFloat = 59, bottom: CGFloat = 34
    var body: some View {
        let dark = screen.scheme == .dark || screen.id == "06a-camera"
        ZStack(alignment: .top) {
            CatalogScreenView(screen: screen)
                .environment(\.staticRender, true)
                .environment(\.staticInsets, EdgeInsets(top: top, leading: 0, bottom: bottom, trailing: 0))
                .padding(.top, top)
                .padding(.bottom, bottom)
                .background(screen.id == "06a-camera" ? Color(hex: "#0F130F") :
                            (screen.scheme == .dark ? FKPalette.dark.bg : FKPalette.light.bg))
            // Simulated status bar (render harness only).
            HStack {
                Text("9:41").font(.system(size: 17, weight: .semibold))
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "cellularbars"); Image(systemName: "wifi"); Image(systemName: "battery.100")
                }.font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(dark ? Color.white : Color.black)
            .padding(.horizontal, 34).padding(.top, 18)
            // Home indicator.
            VStack { Spacer(); Capsule().fill(dark ? Color.white : Color.black).frame(width: 134, height: 5).padding(.bottom, 8) }
        }
        .frame(width: 393, height: 852)
        .clipped()
    }
}

@main
struct RenderMain {
    @MainActor static func main() {
        let args = CommandLine.arguments
        let fontDir = URL(fileURLWithPath: args[1])
        let outDir = URL(fileURLWithPath: args[2])
        let only = args.count > 3 ? Set(args[3].split(separator: ",").map(String.init)) : nil
        FKFonts.register(extraDirectory: fontDir)
        for s in ScreenCatalog.all where only == nil || only!.contains(s.id) {
            let r = ImageRenderer(content: PhoneFrame(screen: s))
            r.scale = 3
            guard let img = r.nsImage, let tiff = img.tiffRepresentation,
                  let rep = NSBitmapImageRep(data: tiff),
                  let png = rep.representation(using: .png, properties: [:]) else { print("FAIL \(s.id)"); continue }
            let url = outDir.appendingPathComponent("\(s.id).png")
            try? png.write(to: url)
            print("wrote \(url.path)")
        }
    }
}
