import SwiftUI

struct GlassPanel<Content: View>: View {
    private let content: Content
    private let padding: CGFloat
    private let cornerRadius: CGFloat
    private let floating: Bool

    init(
        padding: CGFloat = DT.Spacing.lg,
        cornerRadius: CGFloat = DT.Radius.lg,
        floating: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.floating = floating
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let panel = content
            .padding(padding)
            .background(.ultraThinMaterial, in: shape)
            .overlay(
                shape.stroke(Color.white.opacity(0.10), lineWidth: 0.5)
            )

        if floating {
            panel.floatingShadow()
        } else {
            panel
        }
    }
}
