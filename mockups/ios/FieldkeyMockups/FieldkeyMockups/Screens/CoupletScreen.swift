// CoupletScreen.swift — Key moment 1, the hero. DESIGN_ETHOS: icons for chrome, words only for the plant.
import SwiftUI

struct TopBar<Trailing: View>: View {
    var backLabel: String? = "Back"
    var backIcon = "chevron.left"
    @ViewBuilder var trailing: Trailing
    var body: some View {
        HStack(spacing: 0) {
            if let backLabel { IconButton(systemName: backIcon, label: backLabel) }
            Spacer(minLength: 0)
            trailing
        }
        .padding(.horizontal, FKSpace.s3)
        .frame(minHeight: FKSpace.tapTargetMin)
    }
}

extension TopBar where Trailing == EmptyView {
    init(backLabel: String? = "Back", backIcon: String = "chevron.left") {
        self.backLabel = backLabel; self.backIcon = backIcon; self.trailing = EmptyView()
    }
}

/// Wraps word tokens like text; zero spacing (each token carries its own trailing space).
struct WordFlow: Layout {
    var lineGap: CGFloat = 0
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0,
                      height: rows.map(\.height).reduce(0, +) + lineGap * CGFloat(max(0, rows.count - 1)))
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for i in row.items {
                let sz = subviews[i].sizeThatFits(.unspecified)
                subviews[i].place(at: CGPoint(x: x, y: y + row.height - sz.height), proposal: .unspecified)
                x += sz.width
            }
            y += row.height + lineGap
        }
    }
    private struct Row { var items: [Int] = []; var width: CGFloat = 0; var height: CGFloat = 0 }
    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows = [Row()]
        for (i, v) in subviews.enumerated() {
            let sz = v.sizeThatFits(.unspecified)
            if rows[rows.count - 1].width + sz.width > width + 1, !rows[rows.count - 1].items.isEmpty { rows.append(Row()) }
            rows[rows.count - 1].items.append(i)
            rows[rows.count - 1].width += sz.width
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, sz.height)
        }
        return rows
    }
}

/// Lead text: plain words, italic scientific names, and glossary terms (weight 600, dotted fern underline).
/// Each term is its own button with an invisible 48pt-tall hit area that sits above the card's choose
/// gesture, so a term tap opens the glossary and never chooses the lead.
struct LeadText: View {
    @Environment(\.fk) private var fk
    @Environment(\.dynamicTypeSize) private var dts
    let segs: [Seg]
    var style: FKTextStyle = .lead
    var onTerm: (String) -> Void = { _ in }

    private enum Tok { case word(String, italic: Bool), term(String, suffix: String) }
    private var tokens: [Tok] {
        var out: [Tok] = []
        for seg in segs {
            switch seg {
            case .term(let t): out.append(.term(t, suffix: ""))
            case .text(let t), .sci(let t):
                let italic: Bool = { if case .sci = seg { return true }; return false }()
                // Split after each space so wrapping happens between words.
                var t = Substring(t)
                // Punctuation straight after a term stays on the term's line ("corymb;").
                if case .term(let w, _)? = out.last, let first = t.first, first != " " {
                    let end = t.firstIndex(of: " ").map { t.index(after: $0) } ?? t.endIndex
                    out[out.count - 1] = .term(w, suffix: String(t[..<end])); t = t[end...]
                }
                var cur = ""
                for ch in t { cur.append(ch); if ch == " " { out.append(.word(cur, italic: italic)); cur = "" } }
                if !cur.isEmpty { out.append(.word(cur, italic: italic)) }
            }
        }
        return out
    }

    var body: some View {
        let size = style.size * fkScale(dts)
        WordFlow(lineGap: size * (style.lineHeight - 1.22)) {
            ForEach(Array(tokens.enumerated()), id: \.offset) { _, tok in
                switch tok {
                case .word(let w, let italic):
                    Text(w).font(FKFonts.font(style, size: size, italic: italic)).foregroundStyle(fk.text)
                case .term(let t, let suffix):
                    HStack(spacing: 0) {
                    Button { onTerm(t) } label: {
                        Text(t).font(FKFonts.font(style, size: size, weight: 600)).foregroundStyle(fk.text)
                            .overlay(alignment: .bottom) {
                                Line().stroke(fk.primary, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, 4]))
                                    .frame(height: 2).offset(y: 1)
                            }
                    }
                    .buttonStyle(.plain)
                    // Invisible 48pt-tall target, wider than the word; doesn't change layout.
                    .contentShape(Rectangle().inset(by: -max(4, (48 - size * 1.22) / 2)))
                    .accessibilityHint("Shows what \(t) means")
                    if !suffix.isEmpty { Text(suffix).font(FKFonts.font(style, size: size)).foregroundStyle(fk.text) }
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}

struct LeadCard: View {
    @Environment(\.fk) private var fk
    @Environment(\.dynamicTypeSize) private var dts
    let lead: Lead
    var plainWords = false
    var dimmed = false
    var onTerm: (String) -> Void = { _ in }
    var onChoose: () -> Void = {}

    var body: some View {
        let ax = dts.isAccessibilitySize
        Card(padding: FKSpace.s5) {
            VStack(alignment: .leading, spacing: FKSpace.s4) {
                LeadText(segs: lead.segs, onTerm: onTerm)
                if plainWords {
                    Text(lead.plain).fkFont(.leadPlain).foregroundStyle(fk.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if ax {
                    // C-1 precedence at AX sizes: choose straight after the text, figure below.
                    HStack { Spacer(); chooseMark }
                    Plate(height: 140) { FigureView(figure: lead.figure) }
                        .accessibilityLabel(lead.figureAlt)
                } else {
                    HStack(alignment: .center, spacing: FKLayout.leadThumbGap) {
                        Plate(width: FKLayout.leadThumb, height: 64) { FigureView(figure: lead.figure) }
                            .contentShape(Rectangle())
                            .onTapGesture {}   // enlarge the drawing; never chooses
                            .accessibilityElement().accessibilityLabel(lead.figureAlt)
                            .accessibilityHint("Opens a larger drawing")
                        if lead.fromPhoto {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(fk.onAccent)
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(fk.accent))
                                .accessibilityLabel("Suggested by your photo")
                        }
                        Spacer(minLength: 0)
                        chooseMark
                    }
                }
            }
        }
        // The whole card chooses; glossary terms (own buttons, 48pt) and the drawing (enlarge) sit above it.
        .contentShape(RoundedRectangle(cornerRadius: FKRadius.lg))
        .onTapGesture(perform: onChoose)
        .opacity(dimmed ? 0.4 : 1)
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: "Choose this lead", onChoose)
    }

    private var chooseMark: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(fk.onPrimary)
            .frame(width: 48, height: 48)
            .background(Circle().fill(fk.primary))
            .accessibilityElement()
            .accessibilityLabel("Choose \(lead.id)")
            .accessibilityAddTraits(.isButton)
    }
}

/// Quiet pinned bar: the two rescue actions, exactly those words (C-11).
struct RescueBar: View {
    @Environment(\.fk) private var fk
    var body: some View {
        HStack(spacing: FKSpace.s3) {
            QuietButton(title: "I can't tell").accessibilityHint("I can't see this feature on my plant")
            Spacer(minLength: 0)
            QuietButton(title: "Neither fits").accessibilityHint("I can see it and neither matches")
        }
        .padding(.horizontal, FKSpace.s3)
        .frame(height: FKLayout.pinnedBar)
        .frame(maxWidth: .infinity)
        .background(fk.bg.shadow(color: Color(hex: "#21292314"), radius: 12, y: -4).ignoresSafeArea(edges: .bottom))
    }
}

/// Top row: back chevron, quiet path of plant names, More. No couplet number, no counts.
struct PathBar: View {
    @Environment(\.fk) private var fk
    @Environment(\.dynamicTypeSize) private var dts
    let names: [String]       // e.g. ["Asteraceae", "Solidago"]; the last one is italic (genus)
    var body: some View {
        HStack(spacing: 0) {
            IconButton(systemName: "chevron.left", label: "Back")
            HStack(spacing: 6) {
                let shown = dts.isAccessibilitySize ? Array(names.suffix(1)) : names
                ForEach(Array(shown.enumerated()), id: \.offset) { i, n in
                    if i > 0 { Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(fk.textSubtle) }
                    Text(n).fkFont(.caption, italic: i == shown.count - 1).foregroundStyle(fk.textMuted).lineLimit(1)
                }
            }
            .frame(minHeight: FKSpace.tapTargetMin)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Path: \(names.joined(separator: ", "))")
            .accessibilityAddTraits(.isButton)
            Spacer(minLength: 0)
            IconButton(systemName: "ellipsis", label: "More")
        }
        .padding(.horizontal, FKSpace.s3)
        .frame(minHeight: FKSpace.tapTargetMin)
    }
}

/// Per-couplet marker: a tiny quiet icon, no text (ethos). VoiceOver says which.
struct ReviewMark: View {
    @Environment(\.fk) private var fk
    let byPerson: Bool
    var body: some View {
        Image(systemName: byPerson ? "person.fill.checkmark" : "cpu")
            .font(.system(size: 15, weight: .regular))
            .foregroundStyle(fk.textSubtle)
            .frame(width: 24, height: 24)
            .accessibilityLabel(byPerson ? "Read by a person" : "Checked by machine")
    }
}

/// Group not yet machine-verified for this region: one quiet notice, icon + one plant-relevant line.
struct FallbackNotice: View {
    @Environment(\.fk) private var fk
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: FKSpace.s3) {
            Image(systemName: "globe.americas").font(.system(size: 17)).foregroundStyle(fk.primaryStrong).padding(.top, 2)
            Text(text).fkFont(.caption).foregroundStyle(fk.textMuted).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, FKSpace.s5).padding(.vertical, FKSpace.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: FKRadius.md, style: .continuous).fill(fk.surfaceSunken))
        .accessibilityElement(children: .combine)
    }
}

/// After a choice: a brief quiet toast (check + the chosen drawing + undo icon), about 6 s.
struct UndoToast: View {
    @Environment(\.fk) private var fk
    let figure: Figure
    let question: String
    var body: some View {
        HStack(spacing: FKSpace.s3) {
            Image(systemName: "checkmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(fk.primaryStrong)
                .padding(.leading, FKSpace.s3)
            Plate(width: 44, height: 36, radius: FKRadius.sm) { FigureView(figure: figure, lineWidth: 1) }
            IconButton(systemName: "arrow.uturn.backward", label: "Undo: back to \(question)")
        }
        .padding(4)
        .background(Capsule().fill(fk.surface).shadow(color: Color(hex: "#2129231F"), radius: 14, y: 6))
        .overlay(Capsule().strokeBorder(fk.border, lineWidth: FKBorder.hairline))
        .accessibilityElement(children: .contain)
    }
}

struct CoupletScreen: View {
    @Environment(\.fk) private var fk
    @Environment(\.dynamicTypeSize) private var dts
    var couplet = Mock.couplet
    var plainWords = false
    var chosen: String? = nil          // lead id just chosen: other lead fades, undo toast shows
    var onTerm: (String) -> Void = { _ in }

    var body: some View {
        let ax = dts.isAccessibilitySize
        VStack(spacing: 0) {
            PathBar(names: couplet.path)
            FKScroll {
                VStack(alignment: .leading, spacing: FKSpace.leadGap) {
                    HStack(alignment: .firstTextBaseline, spacing: FKSpace.s3) {
                        Text(couplet.question)
                            .fkFont(.title2, weight: 450)
                            .foregroundStyle(fk.text)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        ReviewMark(byPerson: couplet.readByPerson)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, FKSpace.s1)
                    .padding(.top, FKSpace.s3)
                    .padding(.bottom, FKSpace.s4)
                    if let note = couplet.fallbackNote {
                        FallbackNotice(text: note).padding(.bottom, FKSpace.s4)
                    }
                    LeadCard(lead: couplet.a, plainWords: plainWords, dimmed: chosen == couplet.b.id, onTerm: onTerm)
                    LeadCard(lead: couplet.b, plainWords: plainWords, dimmed: chosen == couplet.a.id, onTerm: onTerm)
                    if ax {
                        // At AX sizes the rescue actions scroll under lead 2; only the peek tab is pinned.
                        HStack { QuietButton(title: "I can't tell"); Spacer(); QuietButton(title: "Neither fits") }
                            .padding(.top, FKSpace.s4)
                    }
                }
                .padding(.horizontal, FKSpace.s5)
                .padding(.bottom, FKSpace.s7)
            }
            .overlay(alignment: .bottom) {
                if let c = chosen {
                    UndoToast(figure: c == couplet.a.id ? couplet.a.figure : couplet.b.figure, question: couplet.question)
                        .padding(.bottom, FKSpace.s5)
                }
            }
            if ax { PeekTab(lead: couplet.b) } else { RescueBar() }
        }
        .background(fk.bg.ignoresSafeArea())
    }
}

/// AX1+ (C-1 rule): lead 2 pinned as a peek tab with an equal-weight choose mark. Hidden from VoiceOver.
struct PeekTab: View {
    @Environment(\.fk) private var fk
    let lead: Lead
    var body: some View {
        HStack(spacing: FKSpace.s4) {
            Image(systemName: "arrow.down")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(fk.primaryStrong)
            // The lead's own drawing tells it apart better than truncated words or a number.
            Plate(width: 72, height: 64) { FigureView(figure: lead.figure) }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(fk.onPrimary)
                .frame(width: 64, height: 64)
                .background(Circle().fill(fk.primary))
        }
        .padding(.leading, FKSpace.s6)
        .padding(.trailing, FKSpace.s4)
        .padding(.vertical, FKSpace.s3)
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: FKRadius.xl, topTrailingRadius: FKRadius.xl, style: .continuous)
                .fill(fk.surface)
                .shadow(color: Color(hex: "#2129231F"), radius: 16, y: -6)
                .ignoresSafeArea(edges: .bottom)
        )
        .accessibilityHidden(true)
    }
}

/// "More" on the couplet: plain words toggle, report, photo help, how the key was made.
struct CoupletMoreSheet: View {
    @Environment(\.fk) private var fk
    @State var plain = true
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack { Spacer(); IconButton(systemName: "xmark", label: "Close") }
                .padding(.horizontal, FKSpace.s3)
            VStack(spacing: FKSpace.s1) {
                MoreRow(icon: "text.bubble", title: "Plain words") { FKSwitch(on: plain) }
                MoreRow(icon: "camera", title: "Photo help") { chevron }
                MoreRow(icon: "flag", title: "This step looks wrong") { chevron }
                MoreRow(icon: "info.circle", title: "How this key was made") { chevron }
            }
            .padding(.horizontal, FKSpace.s5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fk.surface)
    }
    private var chevron: some View {
        Image(systemName: "chevron.right").font(.system(size: 15, weight: .semibold)).foregroundStyle(fk.textSubtle)
    }
}

struct MoreRow<Trailing: View>: View {
    @Environment(\.fk) private var fk
    let icon: String
    let title: String
    @ViewBuilder var trailing: Trailing
    var body: some View {
        HStack(spacing: FKSpace.s5) {
            Image(systemName: icon).font(.system(size: 20, weight: .regular)).foregroundStyle(fk.primaryStrong)
                .frame(width: 28)
            Text(title).fkFont(.lead).foregroundStyle(fk.text)
            Spacer(minLength: 0)
            trailing
        }
        .frame(minHeight: 60)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Drawn switch (renders identically in the harness).
struct FKSwitch: View {
    @Environment(\.fk) private var fk
    var on: Bool
    var body: some View {
        Capsule().fill(on ? fk.primary : fk.borderStrong.opacity(0.5))
            .frame(width: 52, height: 32)
            .overlay(alignment: on ? .trailing : .leading) {
                Circle().fill(fk.surface).padding(3).shadow(color: .black.opacity(0.12), radius: 2, y: 1)
            }
            .animation(.easeOut(duration: FKMotion.chip), value: on)
            .accessibilityValue(on ? "On" : "Off")
    }
}
