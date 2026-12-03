// Components.swift — shared mockup building blocks styled from Theme.swift.
import SwiftUI
import CoreText

// MARK: - Environment

private struct PaletteKey: EnvironmentKey { static let defaultValue = FKPalette.light }
private struct StaticRenderKey: EnvironmentKey { static let defaultValue = false }
private struct StaticInsetsKey: EnvironmentKey { static let defaultValue = EdgeInsets() }

extension EnvironmentValues {
    /// Current palette (light / dark), injected by `.fieldkeyTheme()`.
    var fk: FKPalette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
    /// True only in the macOS ImageRenderer harness (Tools/render.sh), where scroll views,
    /// text fields and sheets are drawn as static equivalents.
    var staticRender: Bool {
        get { self[StaticRenderKey.self] }
        set { self[StaticRenderKey.self] = newValue }
    }
    /// Simulated safe-area insets in the harness, so drawn sheets reach the screen edges.
    var staticInsets: EdgeInsets {
        get { self[StaticInsetsKey.self] }
        set { self[StaticInsetsKey.self] = newValue }
    }
}

private struct ThemeRoot: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View {
        content
            .environment(\.fk, scheme == .dark ? .dark : .light)
            .tint(scheme == .dark ? FKPalette.dark.primary : FKPalette.light.primary)
    }
}

extension View {
    func fieldkeyTheme() -> some View { modifier(ThemeRoot()) }
}

// MARK: - Fonts

enum FKFonts {
    /// Registers the bundled OFL fonts (Atkinson Hyperlegible Next, Literata) at runtime.
    static func register(in bundle: Bundle = .main, extraDirectory: URL? = nil) {
        var urls = bundle.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        if let dir = extraDirectory,
           let more = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) {
            urls += more.filter { $0.pathExtension == "ttf" }
        }
        for url in urls {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    private static var cache: [String: Font] = [:]

    /// Exact variable-font instance: wght from the token, opsz tracking the size (Literata).
    static func font(_ style: FKTextStyle, size: CGFloat, weight: Int? = nil, italic: Bool = false) -> Font {
        let w = weight ?? style.weight
        let base: String
        switch (style.family, italic) {
        case (.sans, false): base = "AtkinsonHyperlegibleNext-Regular"
        case (.sans, true): base = "AtkinsonHyperlegibleNext-Italic"
        case (.serif, false): base = "Literata-Regular"
        case (.serif, true): base = "Literata-Italic"
        }
        let key = "\(base)-\(w)-\(size)"
        if let f = cache[key] { return f }
        let ct = CTFontCreateWithName(base as CFString, size, nil)
        // Fall back to the system font if the bundle is missing (prints once per style).
        if (CTFontCopyPostScriptName(ct) as String) != base {
            let f = style.family == .serif
                ? Font.system(size: size, weight: w >= 600 ? .semibold : .regular, design: .serif)
                : Font.system(size: size, weight: w >= 600 ? .semibold : .regular)
            cache[key] = italic ? f.italic() : f
            return cache[key]!
        }
        var axes: [NSNumber: NSNumber] = [0x77676874: NSNumber(value: w)] // 'wght'
        if style.family == .serif { axes[0x6F70737A] = NSNumber(value: Double(min(max(size, 12), 36))) } // 'opsz'
        let desc = CTFontDescriptorCreateWithAttributes([kCTFontVariationAttribute: axes] as CFDictionary)
        let varied = CTFontCreateCopyWithAttributes(ct, size, nil, desc)
        let f = Font(varied)
        cache[key] = f
        return f
    }
}

/// Dynamic Type multiplier (Apple's body-style ratios), never clamped.
func fkScale(_ size: DynamicTypeSize) -> CGFloat {
    switch size {
    case .xSmall: return 0.82
    case .small: return 0.88
    case .medium: return 0.94
    case .large: return 1.0
    case .xLarge: return 1.12
    case .xxLarge: return 1.24
    case .xxxLarge: return 1.35
    case .accessibility1: return 1.65
    case .accessibility2: return 1.94
    case .accessibility3: return 2.35
    case .accessibility4: return 2.76
    case .accessibility5: return 3.12
    @unknown default: return 1.0
    }
}

struct FKText: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dts
    let style: FKTextStyle
    var weight: Int? = nil
    var italic = false
    func body(content: Content) -> some View {
        let size = style.size * fkScale(dts)
        content
            .font(FKFonts.font(style, size: size, weight: weight, italic: italic))
            .tracking(style.tracking * size)
            .lineSpacing(max(0, size * (style.lineHeight - (style.family == .serif ? 1.42 : 1.22))))
    }
}

extension View {
    func fkFont(_ style: FKTextStyle, weight: Int? = nil, italic: Bool = false) -> some View {
        modifier(FKText(style: style, weight: weight, italic: italic))
    }
}

/// Scaled metric that also works in the macOS render harness.
struct FKScaled {
    let dts: DynamicTypeSize
    func callAsFunction(_ v: CGFloat) -> CGFloat { v * max(1, fkScale(dts) * 0.85) }
}

// MARK: - Buttons

struct FKPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? FKMotion.pressScale : 1)
            .animation(.easeOut(duration: FKMotion.press), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

/// Fern pill: the one primary action on a screen.
struct PrimaryButton: View {
    @Environment(\.fk) private var fk
    let title: String
    var systemImage: String? = nil
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            HStack(spacing: FKSpace.s3) {
                if let systemImage { Image(systemName: systemImage).font(.system(size: 17, weight: .semibold)) }
                Text(title).fkFont(.button)
            }
            .foregroundStyle(fk.onPrimary)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Capsule().fill(fk.primary))
        }
        .buttonStyle(FKPressStyle())
    }
}

/// 1px border-strong outline pill.
struct SecondaryButton: View {
    @Environment(\.fk) private var fk
    let title: String
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            Text(title).fkFont(.button)
                .foregroundStyle(fk.text)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Capsule().strokeBorder(fk.borderStrong, lineWidth: FKBorder.control))
        }
        .buttonStyle(FKPressStyle())
    }
}

/// Text-only quiet action, still a 48pt target.
struct QuietButton: View {
    @Environment(\.fk) private var fk
    let title: String
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            Text(title).fkFont(.button)
                .foregroundStyle(fk.primaryStrong)
                .padding(.horizontal, FKSpace.s4)
                .frame(minHeight: FKSpace.tapTargetMin)
        }
        .buttonStyle(FKPressStyle())
    }
}

/// Icon-only control: SF Symbol, 48pt target, VoiceOver label (DESIGN_ETHOS text rule 1).
struct IconButton: View {
    @Environment(\.fk) private var fk
    let systemName: String
    let label: String
    var filled = false
    var tint: Color? = nil
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(filled ? fk.primaryStrong : (tint ?? fk.primaryStrong))
                .frame(width: 44, height: 44)
                .background(Circle().fill(filled ? fk.primaryTint : Color.clear))
                .frame(width: FKSpace.tapTargetMin, height: FKSpace.tapTargetMin)
        }
        .buttonStyle(FKPressStyle())
        .accessibilityLabel(label)
    }
}

// MARK: - Surfaces

struct Card<Content: View>: View {
    @Environment(\.fk) private var fk
    @Environment(\.colorScheme) private var scheme
    var radius: CGFloat = FKRadius.lg
    var padding: CGFloat = FKSpace.s5
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fk.surface)
                    .shadow(color: scheme == .dark ? .clear : Color(hex: "#2129230A"), radius: 1, y: 1)
                    .shadow(color: scheme == .dark ? .clear : Color(hex: "#2129230F"), radius: 6, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(fk.border, lineWidth: FKBorder.hairline)
            )
    }
}

/// Pale fern plate behind a line drawing.
struct Plate<Drawing: View>: View {
    @Environment(\.fk) private var fk
    var width: CGFloat? = nil
    var height: CGFloat
    var radius: CGFloat = FKRadius.md
    @ViewBuilder var drawing: Drawing
    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(fk.primaryTint)
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil)
            .overlay(drawing.padding(height > 100 ? FKSpace.s5 : FKSpace.s3))
    }
}

// MARK: - Chips

enum PlantStatus { case native, nonNative, invasive, protected }

struct StatusChip: View {
    @Environment(\.fk) private var fk
    let status: PlantStatus
    var body: some View {
        let (word, icon, fg, bg): (String, String, Color, Color) = {
            switch status {
            case .native: return ("Native", "leaf.fill", fk.statusNative, fk.statusNativeBg)
            case .nonNative: return ("Non-native", "arrow.triangle.swap", fk.statusNonNative, fk.statusNonNativeBg)
            case .invasive: return ("Invasive", "exclamationmark.triangle.fill", fk.statusInvasive, fk.statusInvasiveBg)
            case .protected: return ("Protected", "shield.lefthalf.filled", fk.statusProtected, fk.statusProtectedBg)
            }
        }()
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold))
            Text(word).fkFont(.caption, weight: 600)
        }
        .foregroundStyle(fg)
        .padding(.horizontal, FKSpace.s4)
        .padding(.vertical, 6)
        .background(Capsule().fill(bg))
    }
}

enum Likelihood { case likely, possible }

/// Likely = pale fern pill + filled circle; possible = dashed outline + half circle (never colour alone).
struct LikelihoodChip: View {
    @Environment(\.fk) private var fk
    let kind: Likelihood
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: kind == .likely ? "circle.fill" : "circle.lefthalf.filled")
                .font(.system(size: 10, weight: .bold))
            Text(kind == .likely ? "likely" : "possible").fkFont(.caption, weight: 600)
        }
        .foregroundStyle(kind == .likely ? fk.likelihoodLikelyFg : fk.likelihoodPossible)
        .padding(.horizontal, FKSpace.s4)
        .padding(.vertical, 5)
        .background {
            if kind == .likely {
                Capsule().fill(fk.likelihoodLikely)
            } else {
                Capsule().strokeBorder(fk.borderStrong, style: StrokeStyle(lineWidth: FKBorder.dashed, dash: [4, 3]))
            }
        }
    }
}

// MARK: - Glossary term (weight 600 + dotted fern underline)

struct TermText: View {
    @Environment(\.fk) private var fk
    let word: String
    var style: FKTextStyle = .lead
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            Text(word)
                .fkFont(style, weight: 600)
                .foregroundStyle(fk.text)
                .overlay(alignment: .bottom) {
                    Line().stroke(fk.primary, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, 4]))
                        .frame(height: 2).offset(y: 2)
                }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Shows what \(word) means")
    }
}

struct Line: Shape {
    func path(in r: CGRect) -> Path { Path { p in p.move(to: CGPoint(x: r.minX, y: r.midY)); p.addLine(to: CGPoint(x: r.maxX, y: r.midY)) } }
}

// MARK: - Static-render-aware containers

/// ScrollView in the app; a top-aligned clipped stack in the ImageRenderer harness.
struct FKScroll<Content: View>: View {
    @Environment(\.staticRender) private var isStatic
    @ViewBuilder var content: Content
    var body: some View {
        if isStatic {
            // Overlay never changes the size, so overflowing content clips at the bottom like a scroll view.
            Color.clear
                .overlay(alignment: .top) { VStack(spacing: 0) { content }.fixedSize(horizontal: false, vertical: true) }
                .clipped()
        } else {
            ScrollView { content }.scrollIndicators(.hidden)
        }
    }
}

/// Text field in the app; a drawn equivalent in the harness.
struct FKField: View {
    @Environment(\.fk) private var fk
    @Environment(\.staticRender) private var isStatic
    let placeholder: String
    @Binding var text: String
    var body: some View {
        Group {
            if isStatic {
                Text(text.isEmpty ? placeholder : text)
                    .foregroundStyle(text.isEmpty ? fk.textSubtle : fk.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                TextField(placeholder, text: $text)
                    .foregroundStyle(fk.text)
                    #if os(iOS)
                    .textInputAutocapitalization(.characters)
                    #endif
                    .autocorrectionDisabled()
            }
        }
        .fkFont(.lead)
        .padding(.horizontal, FKSpace.s6)
        .frame(minHeight: 56)
        .background(Capsule().fill(fk.surface))
        .overlay(Capsule().strokeBorder(fk.borderStrong, lineWidth: FKBorder.control))
    }
}

/// Drawn sheet used by the harness and by the screen switcher's "static" screens.
struct SheetPanel<Content: View>: View {
    @Environment(\.fk) private var fk
    @Environment(\.staticInsets) private var insets
    var heightFraction: CGFloat = 0.5
    @ViewBuilder var content: Content
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                fk.scrim.opacity(0.28).ignoresSafeArea()
                VStack(spacing: 0) {
                    Capsule().fill(fk.borderStrong.opacity(0.6)).frame(width: 36, height: 5).padding(.top, 6)
                    content
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)
                .frame(height: geo.size.height * heightFraction + geo.safeAreaInsets.bottom + insets.bottom)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: FKRadius.xl, topTrailingRadius: FKRadius.xl, style: .continuous)
                        .fill(fk.surface)
                        .shadow(color: Color(hex: "#2129231F"), radius: 16, y: -8)
                )
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .padding(.top, -insets.top)
        .padding(.bottom, -insets.bottom)
    }
}

/// Real `.sheet` with detents in the app; a drawn panel over the base screen in the harness.
struct SheetHost<Base: View, Sheet: View>: View {
    @Environment(\.staticRender) private var isStatic
    @Environment(\.fk) private var fk
    @State private var shown = true
    var large = false
    @ViewBuilder var base: Base
    @ViewBuilder var sheet: Sheet
    var body: some View {
        if isStatic {
            ZStack { base; SheetPanel(heightFraction: large ? 0.86 : 0.5) { sheet } }
        } else {
            base.sheet(isPresented: $shown) {
                sheet
                    .fieldkeyTheme()
                    .presentationDetents(large ? [.large] : [.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(FKRadius.xl)
                    .presentationBackground(fk.surface)
            }
        }
    }
}
