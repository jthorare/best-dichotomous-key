// Drawings.swift — botanical figures as simple SwiftUI Path line drawings (mock art, not to scale).
import SwiftUI

enum Figure: String, CaseIterable {
    case plume        // Solidago: heads on one side of arching branches (secund)
    case corymb       // flat-topped cluster
    case leafVeins    // lance leaf with 3 main veins
    case leafSmooth   // lance leaf, one midrib, toothed
    case aster        // composite head with rays
    case sedge        // Carex: triangular stem + spikes
    case fern         // pinnate frond
    case violet       // heart leaf + flower
    case grass        // blades + open panicle
    case head         // single goldenrod head, close up (rays + disc)
    case stemHairy    // stem segment with hairs
}

struct FigureView: View {
    @Environment(\.fk) private var fk
    let figure: Figure
    var lineWidth: CGFloat = 1.6
    var body: some View {
        ZStack {
            FigureStroke(figure: figure)
                .stroke(fk.primaryStrong, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            FigureDots(figure: figure).fill(fk.primaryStrong)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

// Coordinates are drawn in a 100 x 100 box and scaled to the rect.
private func pt(_ r: CGRect, _ x: CGFloat, _ y: CGFloat) -> CGPoint {
    CGPoint(x: r.minX + x / 100 * r.width, y: r.minY + y / 100 * r.height)
}

struct FigureStroke: Shape {
    let figure: Figure
    func path(in r: CGRect) -> Path {
        var p = Path()
        func m(_ x: CGFloat, _ y: CGFloat) { p.move(to: pt(r, x, y)) }
        func l(_ x: CGFloat, _ y: CGFloat) { p.addLine(to: pt(r, x, y)) }
        func q(_ x: CGFloat, _ y: CGFloat, _ cx: CGFloat, _ cy: CGFloat) { p.addQuadCurve(to: pt(r, x, y), control: pt(r, cx, cy)) }
        func c(_ x: CGFloat, _ y: CGFloat, _ c1x: CGFloat, _ c1y: CGFloat, _ c2x: CGFloat, _ c2y: CGFloat) {
            p.addCurve(to: pt(r, x, y), control1: pt(r, c1x, c1y), control2: pt(r, c2x, c2y))
        }
        switch figure {
        case .plume:
            m(50, 98); q(50, 30, 52, 60); q(46, 8, 48, 18)
            // arching branches
            m(50, 30); q(80, 22, 68, 18); m(50, 40); q(84, 36, 72, 30)
            m(50, 50); q(82, 52, 70, 42); m(49, 34); q(20, 26, 30, 24)
            m(49, 45); q(16, 42, 28, 36)
            // two leaves
            m(51, 72); q(80, 64, 66, 62); q(51, 72, 70, 72)
            m(50, 84); q(22, 76, 36, 74); q(50, 84, 32, 84)
        case .corymb:
            m(50, 98); l(50, 46)
            m(50, 46); q(18, 26, 30, 40); m(50, 46); q(36, 24, 42, 34)
            m(50, 46); l(50, 24); m(50, 46); q(64, 24, 58, 34); m(50, 46); q(82, 26, 70, 40)
            m(51, 70); q(78, 60, 66, 58); q(51, 70, 70, 70)
            m(50, 82); q(24, 72, 36, 70); q(50, 82, 32, 82)
        case .leafVeins:
            m(50, 96); c(50, 4, 14, 70, 22, 22); c(50, 96, 78, 22, 86, 70)
            m(50, 92); l(50, 10)
            m(50, 84); q(34, 22, 32, 56); m(50, 84); q(66, 22, 68, 56)
        case .leafSmooth:
            m(50, 96); c(50, 4, 18, 70, 24, 22); c(50, 96, 76, 22, 82, 70)
            m(50, 92); l(50, 10)
            for y in stride(from: 30, through: 78, by: 12) { m(50, CGFloat(y)); l(36, CGFloat(y) - 8); m(50, CGFloat(y)); l(64, CGFloat(y) - 8) }
        case .aster:
            m(50, 98); q(50, 56, 52, 76)
            for i in 0..<14 {
                let a = Double(i) / 14 * .pi * 2
                m(50 + CGFloat(cos(a)) * 12, 38 + CGFloat(sin(a)) * 12)
                l(50 + CGFloat(cos(a)) * 34, 38 + CGFloat(sin(a)) * 34)
            }
            p.addEllipse(in: CGRect(origin: pt(r, 39, 27), size: CGSize(width: r.width * 0.22, height: r.height * 0.22)))
            m(51, 80); q(76, 70, 66, 70); q(51, 80, 68, 80)
        case .sedge:
            m(50, 98); l(50, 14)
            m(50, 98); q(30, 30, 34, 60); m(50, 98); q(72, 36, 66, 62); m(50, 98); q(20, 54, 30, 70)
            p.addEllipse(in: CGRect(origin: pt(r, 45, 4), size: CGSize(width: r.width * 0.10, height: r.height * 0.20)))
            p.addEllipse(in: CGRect(origin: pt(r, 53, 22), size: CGSize(width: r.width * 0.08, height: r.height * 0.14)))
            p.addEllipse(in: CGRect(origin: pt(r, 39, 30), size: CGSize(width: r.width * 0.08, height: r.height * 0.14)))
        case .fern:
            m(50, 98); q(48, 6, 54, 50)
            for i in 0..<8 {
                let y = CGFloat(20 + i * 9); let w = CGFloat(10 + i * 3)
                m(50, y + 4); q(50 - w, y - 2, 50 - w / 2, y + 6); m(50, y + 4); q(50 + w, y - 2, 50 + w / 2, y + 6)
            }
        case .violet:
            m(36, 98); q(34, 54, 30, 76)
            m(34, 54); c(34, 26, 4, 44, 8, 22); c(34, 54, 48, 22, 64, 34)
            m(62, 98); q(66, 30, 70, 60)
            for (x, y) in [(66.0, 18.0), (78.0, 24.0), (58.0, 26.0), (76.0, 36.0), (62.0, 38.0)] {
                p.addEllipse(in: CGRect(origin: pt(r, CGFloat(x) - 7, CGFloat(y) - 6), size: CGSize(width: r.width * 0.13, height: r.height * 0.11)))
            }
        case .grass:
            m(50, 98); q(48, 20, 52, 60)
            m(50, 98); q(20, 40, 30, 70); m(50, 98); q(80, 46, 70, 72); m(50, 98); q(36, 50, 40, 70)
            for (dx, y) in [(-20.0, 26.0), (18.0, 30.0), (-16.0, 40.0), (14.0, 44.0)] {
                m(49, CGFloat(y) - 6); l(49 + CGFloat(dx), CGFloat(y))
            }
        case .head:
            p.addEllipse(in: CGRect(origin: pt(r, 34, 40), size: CGSize(width: r.width * 0.32, height: r.height * 0.22)))
            for i in 0..<9 {
                let a = Double(i) / 9 * .pi + .pi
                m(50 + CGFloat(cos(a)) * 16, 46 + CGFloat(sin(a)) * 10)
                l(50 + CGFloat(cos(a)) * 34, 42 + CGFloat(sin(a)) * 30)
            }
            m(38, 62); q(50, 96, 40, 80); m(62, 62); q(50, 96, 60, 80)
            m(44, 62); l(46, 70); m(56, 62); l(54, 70); m(50, 62); l(50, 72)
        case .stemHairy:
            m(44, 98); l(44, 2); m(56, 98); l(56, 2)
            for y in stride(from: 8, through: 92, by: 7) {
                let yy = CGFloat(y)
                m(44, yy); l(34, yy - 5); m(56, yy + 3); l(66, yy - 2)
            }
        }
        return p
    }
}

struct FigureDots: Shape {
    let figure: Figure
    func path(in r: CGRect) -> Path {
        var p = Path()
        func dot(_ x: CGFloat, _ y: CGFloat, _ d: CGFloat = 3.2) {
            let s = d / 100 * r.width
            p.addEllipse(in: CGRect(x: pt(r, x, y).x - s / 2, y: pt(r, x, y).y - s / 2, width: s, height: s))
        }
        switch figure {
        case .plume:
            // heads only on the upper side of each arching branch
            for t in stride(from: 0.15, through: 1.0, by: 0.14) {
                for (sx, sy, ex, ey, cx, cy) in [(50.0, 30.0, 80.0, 22.0, 68.0, 18.0), (50.0, 40.0, 84.0, 36.0, 72.0, 30.0),
                                                 (50.0, 50.0, 82.0, 52.0, 70.0, 42.0), (49.0, 34.0, 20.0, 26.0, 30.0, 24.0),
                                                 (49.0, 45.0, 16.0, 42.0, 28.0, 36.0)] {
                    let u = 1 - t
                    let x = u * u * sx + 2 * u * t * cx + t * t * ex
                    let y = u * u * sy + 2 * u * t * cy + t * t * ey
                    dot(CGFloat(x), CGFloat(y) - 3.2)
                }
            }
            for y in stride(from: 10.0, through: 28.0, by: 4.5) { dot(48.5, CGFloat(y)); dot(51.5, CGFloat(y) + 2) }
        case .corymb:
            for x in stride(from: 16.0, through: 84.0, by: 5.5) { dot(CGFloat(x), 22 + CGFloat(abs(x - 50)) * 0.12, 4.2) }
            for x in stride(from: 24.0, through: 76.0, by: 7.0) { dot(CGFloat(x), 17 + CGFloat(abs(x - 50)) * 0.1, 3.6) }
        case .sedge:
            dot(50, 14, 2); dot(57, 29, 2)
        case .head:
            for x in stride(from: 40.0, through: 60.0, by: 5.0) { dot(CGFloat(x), 51, 3) }
        default:
            break
        }
        return p
    }
}
