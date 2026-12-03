// OtherScreens.swift — home, groups, camera, shortlist, species, offline. (No sign-in: the iOS app has no accounts, D-32.)
import SwiftUI

// MARK: 1 Home

/// Home: the nearest region in one tap, every other region open below. No invite, no beta.
struct HomeRegionScreen: View {
    @Environment(\.fk) private var fk
    var body: some View {
        VStack(spacing: 0) {
            TopBar(backLabel: nil) {
                IconButton(systemName: "magnifyingglass", label: "Search plant names")
                IconButton(systemName: "checkmark.icloud", label: "Offline regions")
                IconButton(systemName: "gearshape", label: "Settings")
            }
            FKScroll {
                VStack(alignment: .leading, spacing: FKSpace.s6) {
                    Text("Where are you keying?").fkFont(.title1).foregroundStyle(fk.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, FKSpace.s1)
                    Card(padding: FKSpace.s4) {
                        HStack(spacing: FKSpace.s4) {
                            Plate(width: 72, height: 72) { FigureView(figure: .plume) }
                            Image(systemName: "location").font(.system(size: 15)).foregroundStyle(fk.textSubtle)
                                .accessibilityLabel("Near you")
                            Text(Mock.region).fkFont(.title2).foregroundStyle(fk.text)
                            Spacer(minLength: 0)
                            Image(systemName: "arrow.right").font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(fk.onPrimary)
                                .frame(width: 48, height: 48).background(Circle().fill(fk.primary))
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                    VStack(spacing: 0) {
                        ForEach(Mock.regions, id: \.self) { r in
                            HStack {
                                Text(r).fkFont(.lead).foregroundStyle(fk.text)
                                Spacer()
                                Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(fk.textSubtle)
                            }
                            .frame(minHeight: 52)
                            .overlay(alignment: .top) { Rectangle().fill(fk.border).frame(height: 1) }
                            .accessibilityElement(children: .combine).accessibilityAddTraits(.isButton)
                        }
                    }
                    .padding(.horizontal, FKSpace.s1)
                }
                .padding(.horizontal, FKSpace.s5)
                .padding(.top, FKSpace.s5)
                .padding(.bottom, FKSpace.s8)
            }
        }
        .background(fk.bg.ignoresSafeArea())
    }
}

// MARK: 2 Group chooser

struct GroupChooserScreen: View {
    @Environment(\.fk) private var fk
    private let cols = [GridItem(.flexible(), spacing: FKSpace.s4), GridItem(.flexible(), spacing: FKSpace.s4)]
    var body: some View {
        VStack(spacing: 0) {
            TopBar(backLabel: "Back to regions") { IconButton(systemName: "camera", label: "Photo help") }
            FKScroll {
                VStack(alignment: .leading, spacing: FKSpace.s6) {
                    Text(Mock.region).fkFont(.title1).foregroundStyle(fk.text)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, FKSpace.s1)
                    LazyVGrid(columns: cols, spacing: FKSpace.s4) {
                        ForEach(Mock.groups) { g in GroupTile(group: g) }
                    }
                }
                .padding(.horizontal, FKSpace.s5)
                .padding(.top, FKSpace.s3)
                .padding(.bottom, FKSpace.s7)
            }
        }
        .background(fk.bg.ignoresSafeArea())
    }
}

private struct GroupTile: View {
    @Environment(\.fk) private var fk
    let group: Mock.Group
    var body: some View {
        Card(padding: FKSpace.s3) {
            VStack(alignment: .leading, spacing: FKSpace.s3) {
                Plate(height: 116) { FigureView(figure: group.figure) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(group.name).fkFont(.button).foregroundStyle(fk.text)
                    Text(group.sci).fkFont(.caption, italic: true).foregroundStyle(fk.textMuted)
                }
                .padding(.horizontal, FKSpace.s2)
                .padding(.bottom, FKSpace.s2)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: 6 Camera -> shortlist

struct CameraScreen: View {
    var body: some View {
        let night = Color(hex: "#0F130F"), paper = Color(hex: "#F9FAF4")
        ZStack {
            night.ignoresSafeArea()
            // Mock viewfinder: the goldenrod stem in frame.
            FigureStroke(figure: .plume)
                .stroke(Color(hex: "#C9D8B8").opacity(0.75), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                .overlay(FigureDots(figure: .plume).fill(Color(hex: "#E9C75A")))
                .aspectRatio(1, contentMode: .fit)
                .padding(40)
                .accessibilityHidden(true)
            // Soft framing corners.
            RoundedRectangle(cornerRadius: FKRadius.xl).strokeBorder(paper.opacity(0.35), lineWidth: 1)
                .padding(.horizontal, 28).padding(.vertical, 150)
                .accessibilityHidden(true)
            VStack {
                HStack {
                    IconButton(systemName: "xmark", label: "Close camera", tint: paper)
                    Spacer()
                }
                .padding(.horizontal, FKSpace.s3)
                Spacer()
                HStack {
                    IconButton(systemName: "photo.on.rectangle", label: "Choose from photos", tint: paper)
                    Spacer()
                    Circle().strokeBorder(paper, lineWidth: 4).frame(width: 78, height: 78)
                        .overlay(Circle().fill(paper).padding(9))
                        .accessibilityLabel("Take photo").accessibilityAddTraits(.isButton)
                    Spacer()
                    Color.clear.frame(width: 48, height: 48)
                }
                .padding(.horizontal, FKSpace.s7)
                .padding(.bottom, FKSpace.s6)
            }
        }
        .environment(\.colorScheme, .dark)
    }
}

struct ShortlistScreen: View {
    @Environment(\.fk) private var fk
    var body: some View {
        VStack(spacing: 0) {
            TopBar(backLabel: "Back to camera")
            FKScroll {
                VStack(alignment: .leading, spacing: FKSpace.s4) {
                    Text("Possibilities").fkFont(.title1).foregroundStyle(fk.text)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, FKSpace.s1).padding(.bottom, FKSpace.s3)
                    ForEach(Mock.shortlist) { c in
                        Card(padding: FKSpace.s4) {
                            HStack(spacing: FKSpace.s4) {
                                Plate(width: 64, height: 64) { FigureView(figure: c.figure) }
                                VStack(alignment: .leading, spacing: FKSpace.s2) {
                                    Text(c.name).fkFont(.button).foregroundStyle(fk.text)
                                    Text(c.sci).fkFont(.caption, italic: true).foregroundStyle(fk.textMuted)
                                }
                                Spacer(minLength: 0)
                                LikelihoodChip(kind: c.likelihood)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, FKSpace.s5)
                .padding(.top, FKSpace.s3)
            }
            PrimaryButton(title: "Key it out")
                .padding(.horizontal, FKSpace.s6)
                .padding(.top, FKSpace.s4)
                .padding(.bottom, FKSpace.s4)
                .accessibilityHint("Opens the step that tells these apart")
        }
        .background(fk.bg.ignoresSafeArea())
    }
}

// MARK: 7 Species page

struct SpeciesScreen: View {
    @Environment(\.fk) private var fk
    var body: some View {
        VStack(spacing: 0) {
            TopBar(backLabel: "Path") {
                IconButton(systemName: "info.circle", label: "How this key was made")
            }
            FKScroll {
                VStack(alignment: .leading, spacing: FKSpace.s6) {
                    Plate(height: 180, radius: FKRadius.lg) { FigureView(figure: .plume, lineWidth: 1.8) }
                        .accessibilityLabel("Drawing: Canada goldenrod, heads on the upper side of arching branches")
                    VStack(alignment: .leading, spacing: FKSpace.s3) {
                        Text("Canada goldenrod").fkFont(.title1).foregroundStyle(fk.text)
                            .accessibilityAddTraits(.isHeader)
                        HStack(spacing: FKSpace.s4) {
                            Text("Solidago canadensis").fkFont(.lead, italic: true).foregroundStyle(fk.textMuted)
                            StatusChip(status: .native)
                        }
                    }
                    VStack(alignment: .leading, spacing: FKSpace.s2) {
                        Text("Confirm it").fkFont(.title2).foregroundStyle(fk.text).padding(.bottom, FKSpace.s2)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Mock.confirm, id: \.0) { item in
                            HStack(alignment: .top, spacing: FKSpace.s4) {
                                Image(systemName: item.1 ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 26, weight: .regular))
                                    .foregroundStyle(item.1 ? fk.primary : fk.borderStrong)
                                Text(item.0).fkFont(.lead).foregroundStyle(fk.text)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, FKSpace.s2)
                            .frame(minHeight: 48)
                            .accessibilityElement(children: .combine)
                            .accessibilityValue(item.1 ? "Checked" : "Not checked")
                        }
                    }
                    InfoLine(icon: "arrow.left.arrow.right", text: "Tall goldenrod looks alike: its stem is hairy all the way down and its leaves feel rougher.")
                    InfoLine(icon: "mappin.and.ellipse", text: "Old fields, roadsides and thickets, in every New England state.")
                }
                .padding(.horizontal, FKSpace.s5)
                .padding(.top, FKSpace.s3)
                .padding(.bottom, FKSpace.s8)
            }
        }
        .background(fk.bg.ignoresSafeArea())
    }
}

private struct InfoLine: View {
    @Environment(\.fk) private var fk
    let icon: String
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: FKSpace.s4) {
            Image(systemName: icon).font(.system(size: 18, weight: .regular)).foregroundStyle(fk.primaryStrong)
                .frame(width: 26).padding(.top, 3)
            Text(text).fkFont(.body).foregroundStyle(fk.text).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Species info icon only: honest sources, licenses, what a person read. No "reviewed by" claim.
struct ProvenanceSheet: View {
    @Environment(\.fk) private var fk
    var body: some View {
        VStack(alignment: .leading, spacing: FKSpace.s4) {
            HStack(alignment: .firstTextBaseline) {
                Text("How this key was made").fkFont(.title2).foregroundStyle(fk.text).accessibilityAddTraits(.isHeader)
                Spacer()
                IconButton(systemName: "xmark", label: "Close").offset(x: FKSpace.s3)
            }
            VStack(alignment: .leading, spacing: FKSpace.s3) {
                ForEach(Mock.provenance, id: \.self) { line in
                    Text(line).fkFont(.leadPlain).foregroundStyle(fk.text).fixedSize(horizontal: false, vertical: true)
                }
            }
            VStack(spacing: 0) {
                ForEach(Mock.credits, id: \.0) { c in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(c.0).fkFont(.leadPlain, weight: 600).foregroundStyle(fk.text)
                            Text(c.1).fkFont(.caption).foregroundStyle(fk.textMuted)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(fk.primaryStrong)
                    }
                    .padding(.vertical, FKSpace.s3)
                    .frame(minHeight: 56)
                    .overlay(alignment: .top) { Rectangle().fill(fk.border).frame(height: 1) }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isLink)
                }
            }
            .padding(.top, FKSpace.s2)
        }
        .padding(.horizontal, FKSpace.s6)
        .padding(.top, FKSpace.s4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(fk.surface)
    }
}

// MARK: 8 Offline regions

struct OfflineScreen: View {
    @Environment(\.fk) private var fk
    var body: some View {
        VStack(spacing: 0) {
            TopBar(backLabel: "Back")
            FKScroll {
                VStack(alignment: .leading, spacing: FKSpace.s5) {
                    Text("Offline").fkFont(.title1).foregroundStyle(fk.text)
                        .accessibilityAddTraits(.isHeader).padding(.horizontal, FKSpace.s1)
                    Card {
                        VStack(alignment: .leading, spacing: FKSpace.s4) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: FKSpace.s2) {
                                    Text("New England").fkFont(.title2).foregroundStyle(fk.text)
                                    Text("Text + drawings · 31 MB").fkFont(.caption).foregroundStyle(fk.textMuted)
                                    HStack(spacing: 6) {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(fk.statusSuccess)
                                        Text("Updated 3 weeks ago").fkFont(.caption).foregroundStyle(fk.textMuted)
                                    }
                                }
                                Spacer()
                                IconButton(systemName: "trash", label: "Remove New England download", tint: fk.textMuted)
                                    .offset(x: FKSpace.s3, y: -FKSpace.s3)
                            }
                            Rectangle().fill(fk.border).frame(height: 1)
                            GroupPhotoRow(name: "Goldenrods", size: "18 MB", done: true)
                            GroupPhotoRow(name: "Asters", size: "26 MB", done: false)
                            GroupPhotoRow(name: "Sedges", size: "42 MB", done: false)
                        }
                    }
                    Card {
                        HStack {
                            VStack(alignment: .leading, spacing: FKSpace.s2) {
                                Text("Mid-Atlantic").fkFont(.title2).foregroundStyle(fk.text)
                                Text("Text + drawings · 28 MB").fkFont(.caption).foregroundStyle(fk.textMuted)
                            }
                            Spacer()
                            IconButton(systemName: "arrow.down.circle", label: "Download Mid-Atlantic, 28 MB", filled: true)
                        }
                    }
                }
                .padding(.horizontal, FKSpace.s5)
                .padding(.top, FKSpace.s3)
            }
        }
        .background(fk.bg.ignoresSafeArea())
    }
}

private struct GroupPhotoRow: View {
    @Environment(\.fk) private var fk
    let name: String
    let size: String
    let done: Bool
    var body: some View {
        HStack(spacing: FKSpace.s4) {
            Image(systemName: "photo").font(.system(size: 17)).foregroundStyle(fk.textMuted).frame(width: 26)
            Text(name).fkFont(.lead).foregroundStyle(fk.text)
            Spacer()
            Text(size).fkFont(.caption).foregroundStyle(fk.textMuted)
            Image(systemName: done ? "checkmark.circle.fill" : "arrow.down.circle")
                .font(.system(size: 24))
                .foregroundStyle(done ? fk.statusSuccess : fk.primaryStrong)
                .frame(width: 48, height: 48)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name) photos, \(size), \(done ? "downloaded" : "download")")
    }
}
