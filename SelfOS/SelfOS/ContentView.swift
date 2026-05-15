import SwiftUI

struct ContentView: View {
    @State private var selectedTab: AppTab = .focus

    var body: some View {
        ZStack {
            backgroundGradient

            VStack(spacing: DT.Spacing.lg) {
                appHeader
                SegmentedHeader(selection: $selectedTab)
                content
            }
            .padding(.horizontal, DT.Spacing.lg)
            .padding(.top, DT.Spacing.xl + 4)
            .padding(.bottom, DT.Spacing.lg)
        }
        .background(.ultraThinMaterial)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.white.opacity(0.04),
                Color.clear
            ],
            startPoint: .top,
            endPoint: .center
        )
        .allowsHitTesting(false)
    }

    private var appHeader: some View {
        HStack {
            HStack(spacing: DT.Spacing.sm) {
                Image(systemName: "sparkle")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.tint)
                Text("Self-OS")
                    .font(DT.Typography.title)
            }
            Spacer()
            Text(Date.now, format: .dateTime.year().month().day())
                .font(DT.Typography.caption)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch selectedTab {
        case .focus:
            FocusView()
                .transition(.opacity)
        case .glowUp:
            GlowUpView()
                .transition(.opacity)
        case .sparks:
            SparksView()
                .transition(.opacity)
        }
    }
}

#Preview {
    ContentView()
        .environment(AppEnvironment())
        .frame(width: 480, height: 640)
}
