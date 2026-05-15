import SwiftUI

struct GlassPanel<Content: View>: View {
    private let content: Content
    private let padding: CGFloat
    private let cornerRadius: CGFloat

    init(
        padding: CGFloat = DT.Spacing.lg,
        cornerRadius: CGFloat = DT.Radius.lg,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
            )
            .shadow(
                color: DT.Shadow.panelColor,
                radius: DT.Shadow.panelRadius,
                y: DT.Shadow.panelY
            )
    }
}
