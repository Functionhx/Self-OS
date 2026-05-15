import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case focus = "Focus"
    case glowUp = "Glow Up"
    case sparks = "Sparks"

    var id: String { rawValue }

    var iconSystemName: String {
        switch self {
        case .focus: return "target"
        case .glowUp: return "sparkles"
        case .sparks: return "lightbulb.fill"
        }
    }

    var theme: ModuleTheme {
        switch self {
        case .focus: return .focus
        case .glowUp: return .glowUp
        case .sparks: return .sparks
        }
    }
}

struct SegmentedHeader: View {
    @Binding var selection: AppTab
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: DT.Spacing.xs) {
            ForEach(AppTab.allCases) { tab in
                segment(for: tab)
            }
        }
        .padding(DT.Spacing.xs)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: DT.Radius.md, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DT.Radius.md, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
        .floatingShadow()
    }

    @ViewBuilder
    private func segment(for tab: AppTab) -> some View {
        let isSelected = selection == tab
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                selection = tab
            }
        } label: {
            HStack(spacing: DT.Spacing.sm) {
                Image(systemName: tab.iconSystemName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isSelected ? AnyShapeStyle(tab.theme.gradient) : AnyShapeStyle(Color.secondary))
                Text(tab.rawValue)
                    .font(DT.Typography.caption)
                    .foregroundStyle(isSelected ? Color.primary : Color.secondary)
            }
            .padding(.vertical, DT.Spacing.sm + 2)
            .frame(maxWidth: .infinity)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous)
                        .fill(tab.theme.softFill)
                        .overlay(
                            RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous)
                                .stroke(tab.theme.primary.opacity(0.25), lineWidth: 0.5)
                        )
                        .matchedGeometryEffect(id: "selection", in: namespace)
                }
            }
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
    }
}
