import SwiftUI

enum ScreamTheme {
    static let void = Color(red: 0.025, green: 0.012, blue: 0.018)
    static let ember = Color(red: 1.0, green: 0.14, blue: 0.08)
    static let hot = Color(red: 1.0, green: 0.42, blue: 0.08)
    static let magenta = Color(red: 1.0, green: 0.0, blue: 0.48)
    static let cyan = Color(red: 0.22, green: 0.88, blue: 1.0)
    static let ink = Color(red: 1.0, green: 0.96, blue: 0.92)
    static let muted = Color(red: 0.78, green: 0.68, blue: 0.7)

    static var blastGradient: LinearGradient {
        LinearGradient(
            colors: [ember, hot, magenta, cyan],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

struct ScreamBackdrop: View {
    var body: some View {
        Image("ScreamImpact")
            .resizable()
            .scaledToFill()
            .saturation(1.08)
            .contrast(1.08)
            .overlay(Color.black.opacity(0.22))
            .overlay(
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.15),
                        Color.black.opacity(0.58),
                        Color.black.opacity(0.9)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .ignoresSafeArea()
    }
}

struct GlassPanel<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            )
            .shadow(color: ScreamTheme.ember.opacity(0.28), radius: 22, y: 12)
    }
}
