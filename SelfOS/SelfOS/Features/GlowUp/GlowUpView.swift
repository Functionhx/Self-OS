import SwiftUI

struct GlowUpView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: GlowUpViewModel?
    @State private var showingSettings = false

    private let theme: ModuleTheme = .glowUp

    var body: some View {
        VStack(spacing: DT.Spacing.md) {
            header
            habitList
        }
        .onAppear {
            if viewModel == nil {
                viewModel = GlowUpViewModel(repository: env.habitRepository)
            }
        }
        .sheet(isPresented: $showingSettings) {
            if let vm = viewModel {
                HabitSettingsView(viewModel: vm)
                    .frame(minWidth: 420, minHeight: 460)
            }
        }
    }

    @ViewBuilder
    private var header: some View {
        if let vm = viewModel {
            ModuleHeader(
                theme: theme,
                title: "今日 Glow Up",
                subtitle: progressText(vm: vm)
            ) {
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(theme.gradient)
                        .padding(8)
                        .background(.ultraThinMaterial,
                                    in: RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous)
                                .stroke(theme.primary.opacity(0.2), lineWidth: 0.5)
                        )
                }
                .buttonStyle(.plain)
            }
            if vm.totalCount > 0 {
                themedProgress(value: vm.progress)
            }
        }
    }

    private func themedProgress(value: Double) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.06))
                Capsule()
                    .fill(theme.gradient)
                    .frame(width: max(8, proxy.size.width * value))
            }
        }
        .frame(height: 6)
    }

    private func progressText(vm: GlowUpViewModel) -> String {
        if vm.totalCount == 0 {
            return "去添加你的第一个习惯"
        }
        return "\(vm.completedCount) / \(vm.totalCount) 已完成"
    }

    @ViewBuilder
    private var habitList: some View {
        GlassPanel(padding: DT.Spacing.sm) {
            if let vm = viewModel {
                if vm.habits.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(vm.habits) { habit in
                                HabitRowView(
                                    habit: habit,
                                    isDone: vm.isDone(habit),
                                    theme: theme,
                                    onToggle: { vm.toggle(habit) }
                                )
                            }
                        }
                        .padding(.vertical, DT.Spacing.xs)
                    }
                }
            }
        }
        .frame(maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: DT.Spacing.sm) {
            Image(systemName: "sparkles")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(theme.gradient)
                .opacity(0.7)
            Text("点击右上角设置，添加你的习惯")
                .font(DT.Typography.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, DT.Spacing.xl)
    }
}

private struct HabitRowView: View {
    @Bindable var habit: Habit
    let isDone: Bool
    let theme: ModuleTheme
    let onToggle: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: DT.Spacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(theme.softFill)
                        .frame(width: 32, height: 32)
                    Image(systemName: habit.iconSystemName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(theme.gradient)
                }
                Text(habit.name)
                    .font(DT.Typography.body)
                    .foregroundStyle(isDone ? Color.secondary : Color.primary)
                    .strikethrough(isDone, color: .secondary)
                Spacer()
                ZStack {
                    Circle()
                        .stroke(isDone ? theme.primary : Color.secondary.opacity(0.5),
                                lineWidth: 1.5)
                        .frame(width: 24, height: 24)
                    if isDone {
                        Circle()
                            .fill(theme.gradient)
                            .frame(width: 24, height: 24)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isDone)
            }
            .padding(.horizontal, DT.Spacing.sm)
            .padding(.vertical, DT.Spacing.sm + 2)
            .background(
                RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous)
                    .fill(hovering ? Color.primary.opacity(0.04) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}
