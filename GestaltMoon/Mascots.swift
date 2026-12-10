import SwiftUI

// MARK: - Mascot kinds & settings

enum MascotFriendKind: CaseIterable {
    case tweaky, star, cloud, cat, rocket
}

enum MascotSettings {
    static let enabledKey = "wt.mascotsEnabled"

    /// One switch for the whole app, read directly by
    /// WTCardCornerFriends. The scope argument is ignored.
    static func key(for scope: String) -> String {
        enabledKey
    }

    static var enabled: Bool {
        UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? false
    }
}

/// One mascot character, drawn at the given body size.
struct MascotFriendView: View {
    var kind: MascotFriendKind
    var size: CGFloat = 24

    var body: some View {
        switch kind {
        case .tweaky:
            TweakyMascot(size: size)
        case .star:
            StarFriend(size: size)
        case .cloud:
            CloudFriend(size: size)
        case .cat:
            CatFriend(size: size)
        case .rocket:
            RocketFriend(size: size)
        }
    }
}

// MARK: - Tweaky mascot

struct TweakyMascot: View {
    /// Body diameter in points. The onboarding corners use 30.
    var size: CGFloat = 30

    // Character colors, fixed so Tweaky looks the same in
    // light and dark mode and under every language theme.
    private static let bodyBlue = Color(red: 0.49, green: 0.78, blue: 0.96)
    private static let outlineBlue = Color(red: 0.05, green: 0.48, blue: 0.85)
    private static let dotYellow = Color(red: 1.0, green: 0.76, blue: 0.03)
    private static let cheekPink = Color(red: 0.96, green: 0.66, blue: 0.75)
    private static let dark = Color(red: 0.10, green: 0.11, blue: 0.13)

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width
            // Antenna stem: from the top of the head upward,
            // ending just under the yellow dot.
            RoundedRectangle(cornerRadius: s * 0.02, style: .continuous)
                .fill(Self.outlineBlue)
                .frame(width: s * 0.04, height: s * 0.17)
                .position(x: s * 0.5, y: s * 0.175)
            // Antenna dot.
            Circle()
                .fill(Self.dotYellow)
                .frame(width: s * 0.15, height: s * 0.15)
                .overlay(
                    Circle()
                        .stroke(Self.outlineBlue, lineWidth: s * 0.012)
                )
                .position(x: s * 0.5, y: s * 0.08)
            // Round body with the darker blue outline.
            Circle()
                .fill(Self.bodyBlue)
                .frame(width: s, height: s)
                .overlay(
                    Circle()
                        .stroke(Self.outlineBlue, lineWidth: s * 0.03)
                )
                .position(x: s * 0.5, y: s * 0.74)
            // Eyes: white circles with black pupils.
            Circle()
                .fill(.white)
                .frame(width: s * 0.20, height: s * 0.20)
                .position(x: s * 0.32, y: s * 0.66)
            Circle()
                .fill(.white)
                .frame(width: s * 0.20, height: s * 0.20)
                .position(x: s * 0.68, y: s * 0.66)
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.105, height: s * 0.105)
                .position(x: s * 0.32, y: s * 0.675)
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.105, height: s * 0.105)
                .position(x: s * 0.68, y: s * 0.675)
            // Pink cheeks, outside and below the eyes.
            Circle()
                .fill(Self.cheekPink)
                .frame(width: s * 0.13, height: s * 0.13)
                .position(x: s * 0.18, y: s * 0.86)
            Circle()
                .fill(Self.cheekPink)
                .frame(width: s * 0.13, height: s * 0.13)
                .position(x: s * 0.82, y: s * 0.86)
            // Smile: a shallow curve dipping below the eyes.
            SmileShape()
                .stroke(Self.dark, style: StrokeStyle(lineWidth: s * 0.032, lineCap: .round))
                .frame(width: s * 0.32, height: s * 0.14)
                .position(x: s * 0.5, y: s * 0.86)
        }
        .frame(width: size, height: size * 1.24)
        .accessibilityHidden(true)
    }
}

/// A smile curve: a quadratic Bezier from the left end to the
/// right end, dipping through a control point below the middle.
private struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

// MARK: - Shared friend bits

/// A smile curve, as in TweakyMascot: a quadratic Bezier
/// dipping below the middle.
private struct FriendSmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

/// A triangle: (left base, top, right base), in units of size.
private struct TriangleShape: Shape {
    var left: CGPoint
    var top: CGPoint
    var right: CGPoint

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: left.x * rect.width, y: left.y * rect.height))
        path.addLine(to: CGPoint(x: top.x * rect.width, y: top.y * rect.height))
        path.addLine(to: CGPoint(x: right.x * rect.width, y: right.y * rect.height))
        path.closeSubpath()
        return path
    }
}

// MARK: - Star friend

/// A 5-pointed star: outer points and inner vertices
/// alternating around the center, top point straight up.
private struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.45
        var path = Path()
        for i in 0..<10 {
            let angle = -Double.pi / 2 + Double(i) * Double.pi / 5
            let r = i.isMultiple(of: 2) ? outer : inner
            let point = CGPoint(
                x: cx + CGFloat(cos(angle)) * r,
                y: cy + CGFloat(sin(angle)) * r
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct StarFriend: View {
    /// Body width in points. The face sits inside the star,
    /// so the eyes and smile stay near the center.
    var size: CGFloat = 24

    private static let fillYellow = Color(red: 1.0, green: 0.80, blue: 0.10)
    private static let outlineOrange = Color(red: 0.80, green: 0.42, blue: 0.05)
    private static let dark = Color(red: 0.10, green: 0.11, blue: 0.13)

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width
            StarShape()
                .fill(Self.fillYellow)
                .frame(width: s, height: s)
                .overlay(
                    StarShape()
                        .stroke(Self.outlineOrange, lineWidth: s * 0.03)
                )
                .position(x: s * 0.5, y: s * 0.5)
            // Two black dot eyes.
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.085, height: s * 0.085)
                .position(x: s * 0.40, y: s * 0.50)
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.085, height: s * 0.085)
                .position(x: s * 0.60, y: s * 0.50)
            // Small smile, kept high so its dip stays inside
            // the star (the bottom notch sits at y 0.725).
            FriendSmileShape()
                .stroke(Self.dark, style: StrokeStyle(lineWidth: s * 0.03, lineCap: .round))
                .frame(width: s * 0.28, height: s * 0.09)
                .position(x: s * 0.5, y: s * 0.60)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Cloud friend

struct CloudFriend: View {
    /// Body width in points. The cloud is a row of overlapping
    /// circles with aligned bottoms, so the top is bumpy and
    /// the bottom nearly flat.
    var size: CGFloat = 24

    private static let fillWhite = Color.white
    private static let outlineBlue = Color(red: 0.55, green: 0.75, blue: 0.95)
    private static let dark = Color(red: 0.10, green: 0.11, blue: 0.13)

    /// The puffs: (center x, center y, radius), in units of size.
    private static let puffs: [(CGFloat, CGFloat, CGFloat)] = [
        (0.24, 0.60, 0.18),
        (0.50, 0.52, 0.26),
        (0.76, 0.60, 0.18),
    ]

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width
            // Outline first: every puff stroked, then the same
            // puffs filled white on top — each white fill covers
            // the inner half of its own stroke and the strokes
            // of its neighbours where they overlap, so only the
            // outer silhouette keeps its outline.
            ForEach(0..<Self.puffs.count, id: \.self) { i in
                let puff = Self.puffs[i]
                Circle()
                    .stroke(Self.outlineBlue, lineWidth: s * 0.035)
                    .frame(width: s * puff.2 * 2, height: s * puff.2 * 2)
                    .position(x: s * puff.0, y: s * puff.1)
            }
            ForEach(0..<Self.puffs.count, id: \.self) { i in
                let puff = Self.puffs[i]
                Circle()
                    .fill(Self.fillWhite)
                    .frame(width: s * puff.2 * 2, height: s * puff.2 * 2)
                    .position(x: s * puff.0, y: s * puff.1)
            }
            // Two black dot eyes, on the big middle puff.
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.08, height: s * 0.08)
                .position(x: s * 0.40, y: s * 0.58)
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.08, height: s * 0.08)
                .position(x: s * 0.60, y: s * 0.58)
            // Small smile, inside the middle puff.
            FriendSmileShape()
                .stroke(Self.dark, style: StrokeStyle(lineWidth: s * 0.03, lineCap: .round))
                .frame(width: s * 0.26, height: s * 0.09)
                .position(x: s * 0.5, y: s * 0.68)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Cat friend

struct CatFriend: View {
    /// Body width in points. The ears stick up above the round
    /// face; the face center sits at y 0.58.
    var size: CGFloat = 24

    private static let fillPink = Color(red: 0.99, green: 0.65, blue: 0.75)
    private static let outlinePink = Color(red: 0.90, green: 0.35, blue: 0.52)
    private static let innerEarPink = Color(red: 0.93, green: 0.42, blue: 0.55)
    private static let dark = Color(red: 0.10, green: 0.11, blue: 0.13)

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width
            // Ears first — the face circle draws over their bases.
            TriangleShape(
                left: CGPoint(x: 0.20, y: 0.40),
                top: CGPoint(x: 0.28, y: 0.10),
                right: CGPoint(x: 0.42, y: 0.38)
            )
            .fill(Self.fillPink)
            .overlay(
                TriangleShape(
                    left: CGPoint(x: 0.20, y: 0.40),
                    top: CGPoint(x: 0.28, y: 0.10),
                    right: CGPoint(x: 0.42, y: 0.38)
                )
                .stroke(Self.outlinePink, lineWidth: s * 0.025)
            )
            TriangleShape(
                left: CGPoint(x: 0.58, y: 0.38),
                top: CGPoint(x: 0.72, y: 0.10),
                right: CGPoint(x: 0.80, y: 0.40)
            )
            .fill(Self.fillPink)
            .overlay(
                TriangleShape(
                    left: CGPoint(x: 0.58, y: 0.38),
                    top: CGPoint(x: 0.72, y: 0.10),
                    right: CGPoint(x: 0.80, y: 0.40)
                )
                .stroke(Self.outlinePink, lineWidth: s * 0.025)
            )
            // Inner ears.
            TriangleShape(
                left: CGPoint(x: 0.26, y: 0.36),
                top: CGPoint(x: 0.29, y: 0.20),
                right: CGPoint(x: 0.36, y: 0.35)
            )
            .fill(Self.innerEarPink)
            TriangleShape(
                left: CGPoint(x: 0.64, y: 0.35),
                top: CGPoint(x: 0.71, y: 0.20),
                right: CGPoint(x: 0.74, y: 0.36)
            )
            .fill(Self.innerEarPink)
            // Round face with the darker-pink outline.
            Circle()
                .fill(Self.fillPink)
                .frame(width: s * 0.72, height: s * 0.72)
                .overlay(
                    Circle()
                        .stroke(Self.outlinePink, lineWidth: s * 0.03)
                )
                .position(x: s * 0.5, y: s * 0.58)
            // Three whiskers each side, fanning out from the
            // face edge.
            ForEach(0..<3, id: \.self) { i in
                let y = s * (0.50 + CGFloat(i) * 0.08)
                let dy = s * (CGFloat(i) - 1) * 0.06
                Path { path in
                    path.move(to: CGPoint(x: s * 0.16, y: y))
                    path.addLine(to: CGPoint(x: s * 0.01, y: y + dy))
                }
                .stroke(Self.outlinePink, style: StrokeStyle(lineWidth: s * 0.018, lineCap: .round))
                Path { path in
                    path.move(to: CGPoint(x: s * 0.84, y: y))
                    path.addLine(to: CGPoint(x: s * 0.99, y: y + dy))
                }
                .stroke(Self.outlinePink, style: StrokeStyle(lineWidth: s * 0.018, lineCap: .round))
            }
            // Two black dot eyes.
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.09, height: s * 0.09)
                .position(x: s * 0.36, y: s * 0.55)
            Circle()
                .fill(Self.dark)
                .frame(width: s * 0.09, height: s * 0.09)
                .position(x: s * 0.64, y: s * 0.55)
            // Small smile.
            FriendSmileShape()
                .stroke(Self.dark, style: StrokeStyle(lineWidth: s * 0.03, lineCap: .round))
                .frame(width: s * 0.26, height: s * 0.09)
                .position(x: s * 0.5, y: s * 0.70)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Rocket friend

struct RocketFriend: View {
    /// Body width in points. Total height is 1.3x: the body
    /// on top, the flame below it.
    var size: CGFloat = 24

    private static let bodyBlue = Color(red: 0.55, green: 0.82, blue: 0.98)
    private static let outlineBlue = Color(red: 0.05, green: 0.48, blue: 0.85)
    private static let windowBlue = Color(red: 0.75, green: 0.90, blue: 1.0)
    private static let finPink = Color(red: 0.98, green: 0.55, blue: 0.70)
    private static let finOutline = Color(red: 0.90, green: 0.30, blue: 0.50)
    private static let flameOrange = Color(red: 1.0, green: 0.55, blue: 0.10)
    private static let flameYellow = Color(red: 1.0, green: 0.80, blue: 0.10)

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width
            // Flame first — the body draws over its top.
            Path { path in
                path.move(to: CGPoint(x: s * 0.38, y: s * 0.74))
                path.addQuadCurve(
                    to: CGPoint(x: s * 0.50, y: s * 1.08),
                    control: CGPoint(x: s * 0.34, y: s * 0.92)
                )
                path.addQuadCurve(
                    to: CGPoint(x: s * 0.62, y: s * 0.74),
                    control: CGPoint(x: s * 0.66, y: s * 0.92)
                )
                path.closeSubpath()
            }
            .fill(Self.flameOrange)
            Path { path in
                path.move(to: CGPoint(x: s * 0.44, y: s * 0.74))
                path.addQuadCurve(
                    to: CGPoint(x: s * 0.50, y: s * 0.95),
                    control: CGPoint(x: s * 0.42, y: s * 0.86)
                )
                path.addQuadCurve(
                    to: CGPoint(x: s * 0.56, y: s * 0.74),
                    control: CGPoint(x: s * 0.58, y: s * 0.86)
                )
                path.closeSubpath()
            }
            .fill(Self.flameYellow)
            // Pink fins at the body's lower sides.
            TriangleShape(
                left: CGPoint(x: 0.28, y: 0.55),
                top: CGPoint(x: 0.10, y: 0.78),
                right: CGPoint(x: 0.28, y: 0.74)
            )
            .fill(Self.finPink)
            .overlay(
                TriangleShape(
                    left: CGPoint(x: 0.28, y: 0.55),
                    top: CGPoint(x: 0.10, y: 0.78),
                    right: CGPoint(x: 0.28, y: 0.74)
                )
                .stroke(Self.finOutline, lineWidth: s * 0.02)
            )
            TriangleShape(
                left: CGPoint(x: 0.72, y: 0.55),
                top: CGPoint(x: 0.90, y: 0.78),
                right: CGPoint(x: 0.72, y: 0.74)
            )
            .fill(Self.finPink)
            .overlay(
                TriangleShape(
                    left: CGPoint(x: 0.72, y: 0.55),
                    top: CGPoint(x: 0.90, y: 0.78),
                    right: CGPoint(x: 0.72, y: 0.74)
                )
                .stroke(Self.finOutline, lineWidth: s * 0.02)
            )
            // Light-blue body: pointed nose, straight sides,
            // flat bottom — with the blue outline.
            Path { path in
                path.move(to: CGPoint(x: s * 0.50, y: s * 0.02))
                path.addQuadCurve(
                    to: CGPoint(x: s * 0.72, y: s * 0.30),
                    control: CGPoint(x: s * 0.68, y: s * 0.10)
                )
                path.addLine(to: CGPoint(x: s * 0.72, y: s * 0.72))
                path.addLine(to: CGPoint(x: s * 0.28, y: s * 0.72))
                path.addLine(to: CGPoint(x: s * 0.28, y: s * 0.30))
                path.addQuadCurve(
                    to: CGPoint(x: s * 0.50, y: s * 0.02),
                    control: CGPoint(x: s * 0.32, y: s * 0.10)
                )
                path.closeSubpath()
            }
            .fill(Self.bodyBlue)
            .overlay(
                Path { path in
                    path.move(to: CGPoint(x: s * 0.50, y: s * 0.02))
                    path.addQuadCurve(
                        to: CGPoint(x: s * 0.72, y: s * 0.30),
                        control: CGPoint(x: s * 0.68, y: s * 0.10)
                    )
                    path.addLine(to: CGPoint(x: s * 0.72, y: s * 0.72))
                    path.addLine(to: CGPoint(x: s * 0.28, y: s * 0.72))
                    path.addLine(to: CGPoint(x: s * 0.28, y: s * 0.30))
                    path.addQuadCurve(
                        to: CGPoint(x: s * 0.50, y: s * 0.02),
                        control: CGPoint(x: s * 0.32, y: s * 0.10)
                    )
                    path.closeSubpath()
                }
                .stroke(Self.outlineBlue, lineWidth: s * 0.03)
            )
            // Round window: light-blue circle, darker ring.
            Circle()
                .fill(Self.windowBlue)
                .frame(width: s * 0.28, height: s * 0.28)
                .overlay(
                    Circle()
                        .stroke(Self.outlineBlue, lineWidth: s * 0.025)
                )
                .position(x: s * 0.5, y: s * 0.42)
        }
        .frame(width: size, height: size * 1.3)
        .accessibilityHidden(true)
    }
}

// MARK: - Card-corner friends

/// Decorates a card's four corners with the mascots: Tweaky
/// plus the four friends, a different character in each
/// corner. `variant` rotates the lineup through the five
/// characters, so each card shows a different arrangement:
///
/// - variant 0: star, tweaky, cloud, cat
/// - variant 1: tweaky, cloud, cat, rocket
/// - variant 2: cloud, cat, rocket, star
/// - variant 3: cat, rocket, star, tweaky
/// - variant 4: rocket, star, tweaky, cloud
///
/// `scope` is kept for source compatibility but ignored — the
/// one home toggle in ContentView's Settings section controls
/// every screen at once.
struct WTCardCornerFriends: ViewModifier {
    var variant: Int
    var size: CGFloat
    var scope: String

    @AppStorage private var mascotsEnabled: Bool

    init(variant: Int = 0, size: CGFloat = 24, scope: String = "app") {
        self.variant = variant
        self.size = size
        self.scope = scope
        _mascotsEnabled = AppStorage(
            wrappedValue: false,
            MascotSettings.key(for: scope)
        )
    }

    /// The four characters for a variant, in corner order
    /// (top-leading, top-trailing, bottom-leading,
    /// bottom-trailing) — a rotating window over the five
    /// mascots, so every corner shows a different character.
    static func kinds(for variant: Int) -> [MascotFriendKind] {
        let all = MascotFriendKind.allCases
        let start = ((variant % all.count) + all.count) % all.count
        return (0..<4).map { all[(start + $0) % all.count] }
    }

    func body(content: Content) -> some View {
        Group {
            if mascotsEnabled {
                let kinds = Self.kinds(for: variant)
                content
                    .overlay(alignment: .topLeading) {
                        MascotFriendView(kind: kinds[0], size: size)
                            .offset(x: -10, y: -12)
                            .allowsHitTesting(false)
                    }
                    .overlay(alignment: .topTrailing) {
                        MascotFriendView(kind: kinds[1], size: size)
                            .offset(x: 10, y: -12)
                            .allowsHitTesting(false)
                    }
                    .overlay(alignment: .bottomLeading) {
                        MascotFriendView(kind: kinds[2], size: size)
                            .offset(x: -10, y: 12)
                            .allowsHitTesting(false)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        MascotFriendView(kind: kinds[3], size: size)
                            .offset(x: 10, y: 12)
                            .allowsHitTesting(false)
                    }
            } else {
                content
            }
        }
    }
}

extension View {
    /// Fills a card's empty corners with Tweaky and his
    /// friends — a different character in each corner, the
    /// lineup rotating with `variant`. `scope` is ignored; the
    /// one home switch controls every screen.
    func wtCardCornerFriends(
        variant: Int = 0,
        size: CGFloat = 24,
        scope: String = "app"
    ) -> some View {
        modifier(WTCardCornerFriends(variant: variant, size: size, scope: scope))
    }
}
