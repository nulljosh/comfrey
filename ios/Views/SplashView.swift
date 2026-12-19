import SwiftUI

/// The opening screen: the icon's stethoscope draws itself on its blue tile, then the name rises.
/// The same drawing as src/components/Splash.jsx. With Reduce Motion on, it is simply there.
struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    var body: some View {
        VStack(spacing: 20) {
            StethoscopeShape()
                .trim(from: 0, to: drawn ? 1 : 0)
                .stroke(.white, style: StrokeStyle(lineWidth: 112 * 72 / 1024, lineCap: .round, lineJoin: .round))
                .frame(width: 112, height: 112)
                .background(Color(red: 0, green: 116 / 255, blue: 217 / 255),
                            in: RoundedRectangle(cornerRadius: 25, style: .continuous))
                .scaleEffect(drawn ? 1 : 0.85)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.9), value: drawn)

            Text("Machaon")
                .font(.largeTitle.bold())
                .opacity(drawn ? 1 : 0)
                .offset(y: drawn ? 0 : 12)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.4).delay(0.5), value: drawn)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.groupedCard.ignoresSafeArea())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Machaon")
        .onAppear { drawn = true }
    }
}

/// brand/mark.svg as a path, in its 1024 point square.
struct StethoscopeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x + 7, y: y + 24) }
        path.move(to: point(246, 226))
        path.addQuadCurve(to: point(290, 310), control: point(290, 252))
        path.addLine(to: point(290, 400))
        path.addArc(center: point(400, 400), radius: 110, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        path.addLine(to: point(510, 310))
        path.addQuadCurve(to: point(554, 226), control: point(510, 252))
        path.move(to: point(400, 510))
        path.addLine(to: point(400, 600))
        path.addArc(center: point(550, 600), radius: 150, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        path.addLine(to: point(700, 540))
        path.addEllipse(in: CGRect(x: 643, y: 410, width: 128, height: 128))
        return path.applying(CGAffineTransform(scaleX: rect.width / 1024, y: rect.height / 1024))
    }
}
