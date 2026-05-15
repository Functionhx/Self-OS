import SwiftUI

struct ContentView: View {
    @State private var selectedTab: AppTab = .focus

    /// 宽度阈值：超过此宽度时切换到三栏并列布局
    private let splitThreshold: CGFloat = 880

    var body: some View {
        GeometryReader { proxy in
            let isWide = proxy.size.width >= splitThreshold

            ZStack {
                backgroundDecor

                VStack(spacing: DT.Spacing.lg) {
                    appHeader
                    if !isWide {
                        SegmentedHeader(selection: $selectedTab)
                    }
                    content(isWide: isWide)
                }
                .padding(.horizontal, DT.Spacing.xl)
                .padding(.top, DT.Spacing.xl + 8)
                .padding(.bottom, DT.Spacing.lg)
            }
            .background(.ultraThinMaterial)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: isWide)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 多彩柔和的背景装饰光斑
    private var backgroundDecor: some View {
        ZStack {
            // 左上：珊瑚红
            Circle()
                .fill(ModuleTheme.focus.primary.opacity(0.18))
                .frame(width: 360, height: 360)
                .blur(radius: 90)
                .offset(x: -180, y: -240)
            // 右上：薰衣草紫
            Circle()
                .fill(ModuleTheme.glowUp.primary.opacity(0.18))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .offset(x: 200, y: -200)
            // 下方：电光蓝
            Circle()
                .fill(ModuleTheme.sparks.primary.opacity(0.18))
                .frame(width: 380, height: 380)
                .blur(radius: 100)
                .offset(x: 0, y: 280)
        }
        .allowsHitTesting(false)
    }

    private var appHeader: some View {
        HStack(alignment: .center) {
            HStack(spacing: DT.Spacing.sm) {
                Image(systemName: "sparkle")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(LinearGradient.appBrand)
                Text("Self-OS")
                    .font(DT.Typography.display)
                    .foregroundStyle(LinearGradient.appBrand)
            }
            Spacer()
            Text(Date.now, format: .dateTime.year().month().day().weekday(.wide))
                .font(DT.Typography.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, DT.Spacing.md)
                .padding(.vertical, DT.Spacing.sm)
                .background(.ultraThinMaterial,
                            in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                .floatingShadow()
        }
    }

    @ViewBuilder
    private func content(isWide: Bool) -> some View {
        if isWide {
            HStack(alignment: .top, spacing: DT.Spacing.lg) {
                FocusView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                GlowUpView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                SparksView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else {
            ZStack {
                switch selectedTab {
                case .focus: FocusView()
                case .glowUp: GlowUpView()
                case .sparks: SparksView()
                }
            }
            .transition(.opacity)
        }
    }
}

#Preview("Compact") {
    ContentView()
        .environment(AppEnvironment())
        .frame(width: 600, height: 760)
}

#Preview("Wide") {
    ContentView()
        .environment(AppEnvironment())
        .frame(width: 1000, height: 820)
}
