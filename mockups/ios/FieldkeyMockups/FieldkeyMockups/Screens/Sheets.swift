// Sheets.swift — Glossary (medium detent) and the "I can't tell" / "Neither fits" helper.
import SwiftUI

struct GlossarySheet: View {
    @Environment(\.fk) private var fk
    var term = Mock.corymb
    var body: some View {
        VStack(alignment: .leading, spacing: FKSpace.s5) {
            HStack(alignment: .firstTextBaseline) {
                Text(term.word).fkFont(.title2).foregroundStyle(fk.text).accessibilityAddTraits(.isHeader)
                Spacer()
                IconButton(systemName: "xmark", label: "Close").offset(x: FKSpace.s3)
            }
            Text(term.definition)
                .fkFont(.body).foregroundStyle(fk.text)
                .fixedSize(horizontal: false, vertical: true)
            Plate(height: 150) { FigureView(figure: term.figure) }
                .accessibilityLabel("Drawing: a corymb, heads level across the top")
        }
        .padding(.horizontal, FKSpace.s6)
        .padding(.top, FKSpace.s4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(fk.surface)
    }
}

/// One sheet for both rescue actions; the matching first line is shown first (C-11).
struct CantTellSheet: View {
    @Environment(\.fk) private var fk
    var neitherFits = false
    var body: some View {
        VStack(alignment: .leading, spacing: FKSpace.s6) {
            HStack(alignment: .firstTextBaseline) {
                Text(neitherFits ? "I can see it and neither matches" : "I can't see this feature on my plant")
                    .fkFont(.title2).foregroundStyle(fk.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: FKSpace.s3)
                IconButton(systemName: "xmark", label: "Close").offset(x: FKSpace.s3)
            }

            // What's left on each side: plant names, the information people want here.
            HStack(alignment: .top, spacing: FKSpace.s4) {
                SideColumn(figure: .corymb, alt: "Flat-topped cluster", names: Mock.leftA)
                SideColumn(figure: .plume, alt: "Arching, one-sided branches", names: Mock.leftB)
            }

            VStack(alignment: .leading, spacing: FKSpace.s3) {
                FeatureRow(figure: .leafVeins, title: "Leaves: 3 main veins, or 1?")
                FeatureRow(figure: .stemHairy, title: "Stem: hairy, or smooth?")
                if neitherFits {
                    MoreRow(icon: "flag", title: "This step looks wrong") {
                        Image(systemName: "chevron.right").font(.system(size: 15, weight: .semibold)).foregroundStyle(fk.textSubtle)
                    }
                    .padding(.horizontal, FKSpace.s1)
                }
            }
        }
        .padding(.horizontal, FKSpace.s6)
        .padding(.top, FKSpace.s4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(fk.surface)
    }
}

private struct SideColumn: View {
    @Environment(\.fk) private var fk
    let figure: Figure
    let alt: String
    let names: [String]
    var body: some View {
        VStack(alignment: .leading, spacing: FKSpace.s4) {
            Plate(height: 96) { FigureView(figure: figure) }.accessibilityLabel(alt)
            VStack(alignment: .leading, spacing: FKSpace.s2) {
                ForEach(names, id: \.self) { n in
                    Text(n).fkFont(.caption).foregroundStyle(fk.text).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct FeatureRow: View {
    @Environment(\.fk) private var fk
    let figure: Figure
    let title: String
    var body: some View {
        HStack(spacing: FKSpace.s4) {
            Plate(width: 48, height: 48, radius: FKRadius.sm) { FigureView(figure: figure, lineWidth: 1.3) }
            Text(title).fkFont(.lead).foregroundStyle(fk.text)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 15, weight: .semibold)).foregroundStyle(fk.textSubtle)
        }
        .padding(.vertical, FKSpace.s2)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
