// MockData.swift — Solidago / New England fixture. Mock content only; wording is illustrative.
import Foundation

enum Seg { case text(String), term(String), sci(String) }

struct Lead: Identifiable {
    let id: String
    let segs: [Seg]
    let plain: String
    let figure: Figure
    let figureAlt: String
    var fromPhoto = false
}

struct Couplet {
    let question: String
    let a: Lead
    let b: Lead
    let path: [String]                 // plant names only, e.g. family > genus
    var readByPerson = true            // per-couplet marker
    var fallbackNote: String? = nil    // group not machine-verified here yet
}

enum Mock {
    static let region = "New England"

    static let couplet = Couplet(
        question: "How are the flower heads arranged?",
        a: Lead(id: "4a",
                segs: [.text("Heads in a flat-topped cluster, a "), .term("corymb"),
                       .text("; stem leaves stiff, rough above, with 3 main veins")],
                plain: "The flowers form a flat top, like a table. Leaves feel like fine sandpaper.",
                figure: .corymb,
                figureAlt: "Drawing: flower heads in one flat-topped cluster"),
        b: Lead(id: "4b",
                segs: [.text("Heads along one side of arching branches, "), .term("secund"),
                       .text(", in a plume-like cluster; stem leaves smooth to finely hairy")],
                plain: "The flowers sit on the top side of curving branches, like a plume.",
                figure: .plume,
                figureAlt: "Drawing: flower heads on the upper side of arching branches",
                fromPhoto: false),
        path: ["Asteraceae", "Solidago"])

    /// Violets in New England: not machine-verified yet, so the national key is used.
    static let violetCouplet = Couplet(
        question: "Where do the flowers grow?",
        a: Lead(id: "1a",
                segs: [.text("No leafy stem: leaves and flower stalks all rise from the base, or from a "), .term("rhizome"),
                       .text(" at the soil line")],
                plain: "Everything comes straight up out of the ground.",
                figure: .violet,
                figureAlt: "Drawing: heart-shaped leaf and a flower on stalks from the base"),
        b: Lead(id: "1b",
                segs: [.text("A leafy stem: flowers on stalks from the "), .term("leaf axils"), .text(" along the stem")],
                plain: "The flowers come out where the leaves meet an upright stem.",
                figure: .leafSmooth,
                figureAlt: "Drawing: an upright stem with leaves along it"),
        path: ["Violaceae", "Viola"],
        readByPerson: false,
        fallbackNote: "Violets isn't checked for New England yet, so this uses the national key: some steps cover plants that don't grow here.")

    // Long lead for the AX3 check (the longest lead in the fixture).
    static let longLeadA = couplet.a

    struct Term { let word: String; let say: String; let definition: String; let figure: Figure; let contrast: Figure? }
    static let corymb = Term(
        word: "Corymb", say: "KOR-imb",
        definition: "A flat-topped flower cluster. The outer stalks are longer than the inner ones, so all the heads sit at about the same height.",
        figure: .corymb, contrast: .plume)

    struct Group: Identifiable { let id: String; let name: String; let sci: String; let figure: Figure }
    static let groups: [Group] = [
        .init(id: "sol", name: "Goldenrods", sci: "Solidago", figure: .plume),
        .init(id: "ast", name: "Asters", sci: "Symphyotrichum", figure: .aster),
        .init(id: "car", name: "Sedges", sci: "Carex", figure: .sedge),
        .init(id: "fer", name: "Ferns", sci: "Polypodiopsida", figure: .fern),
        .init(id: "vio", name: "Violets", sci: "Viola", figure: .violet),
        .init(id: "gra", name: "Grasses", sci: "Poaceae", figure: .grass),
    ]

    struct Candidate: Identifiable { let id = UUID(); let name: String; let sci: String; let figure: Figure; let likelihood: Likelihood }
    static let shortlist: [Candidate] = [
        .init(name: "Canada goldenrod", sci: "Solidago canadensis", figure: .plume, likelihood: .likely),
        .init(name: "Tall goldenrod", sci: "Solidago altissima", figure: .plume, likelihood: .likely),
        .init(name: "Early goldenrod", sci: "Solidago juncea", figure: .plume, likelihood: .possible),
        .init(name: "Gray goldenrod", sci: "Solidago nemoralis", figure: .plume, likelihood: .possible),
    ]

    static let leftA = ["Stiff goldenrod", "Upland white goldenrod"]
    static let leftB = ["Canada goldenrod", "Tall goldenrod", "Early goldenrod", "Gray goldenrod", "Rough-stemmed goldenrod"]

    static let confirm: [(String, Bool)] = [
        ("Stem finely hairy in the upper half, smooth below", true),
        ("Leaves with 3 main veins, sharply toothed", true),
        ("Heads on the upper side of arching branches", true),
        ("Rays tiny, 10 to 17 per head", false),
    ]

    static let provenance = [
        "Facts from SEINet (CC BY), USDA PLANTS (public domain), Gray's Manual 1908 (public domain).",
        "Wording drafted by AI.",
        "Machine-checked; 12 of 385 steps read by a person (New England team).",
    ]
    static let credits: [(String, String)] = [
        ("SEINet Portal Network", "CC BY 4.0"),
        ("USDA PLANTS Database", "Public domain"),
        ("Gray's Manual of Botany, 8th ed., 1908", "Public domain"),
    ]
    static let regions = ["Mid-Atlantic", "Southeast", "Florida", "Great Lakes", "Great Plains", "Texas",
                          "Rocky Mountains", "Southwest", "California", "Pacific Northwest", "Alaska", "Hawaii"]
}
