import SwiftUI

struct GlowUpView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: GlowUpViewModel?
    @State private var showingSettings = false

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
                    .frame(minWidth: 380, minHeight: 420)
            }
        }
    }

    @ViewBuilder
    private var header: some View {
        if let vm = viewModel {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("今日 Glow Up")
                        .font(DT.Typography.headline)
                    Text(progressText(vm: vm))
                        .font(DT.Typography.caption)
                        .foregroundStyle(.secondary)
                    if vm.totalCount > 0 {
                        ProgressView(value: vm.progress)
                            .progressViewStyle(.linear)
                            .tint(.accentColor)
                            .frame(maxWidth: 220)
                    }
                }
                Spacer()
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .padding(8)
                        .background(.ultraThinMaterial,
                                    in: RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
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
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(.tertiary)
            Text("点击右上角设置，添加你的习惯")
                .font(DT.Typography.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, DT.Spacing.xl)
    }
}

private struct HabitRowView: View {
    let habit: Habit
    let isDone: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: DT.Spacing.md) {
                Image(systemName: habit.iconSystemName)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(isDone ? Color.accentColor : Color.secondary)
                    .frame(width: 24)
                Text(habit.name)
                    .font(DT.Typography.body)
                    .foregroundStyle(isDone ? Color.secondary : Color.primary)
                    .strikethrough(isDone, color: .secondary)
                Spacer()
                ZStack {
                    Circle()
                        .stroke(isDone ? Color.accentColor : Color.secondary.opacity(0.5),
                                lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                    if isDone {
                        Circle()
                            .fill(Color.accentColor)
                            .frame(width: 14, height: 14)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isDone)
            }
            .padding(.horizontal, DT.Spacing.sm)
            .padding(.vertical, DT.Spacing.sm + 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
