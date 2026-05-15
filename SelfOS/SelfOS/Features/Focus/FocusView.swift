import SwiftUI

struct FocusView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: FocusViewModel?
    @FocusState private var inputFocused: Bool

    private let theme: ModuleTheme = .focus

    var body: some View {
        VStack(spacing: DT.Spacing.md) {
            header
            taskList
            inputBar
        }
        .onAppear {
            if viewModel == nil {
                viewModel = FocusViewModel(repository: env.mitRepository)
            }
        }
    }

    @ViewBuilder
    private var header: some View {
        if let vm = viewModel {
            ModuleHeader(
                theme: theme,
                title: "今日聚焦",
                subtitle: progressText(vm: vm)
            )
        }
    }

    private func progressText(vm: FocusViewModel) -> String {
        if vm.totalCount == 0 {
            return "今天最重要的事是什么？"
        }
        return "\(vm.totalCount) 项 · 已完成 \(vm.completedCount)"
    }

    @ViewBuilder
    private var taskList: some View {
        GlassPanel(padding: DT.Spacing.sm) {
            if let vm = viewModel {
                if vm.tasks.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(vm.tasks) { task in
                                MITRowView(
                                    task: task,
                                    theme: theme,
                                    onToggle: { vm.toggle(task) },
                                    onDelete: { vm.delete(task) }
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
            Image(systemName: "target")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(theme.gradient)
                .opacity(0.7)
            Text("写下第一件最重要的事")
                .font(DT.Typography.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, DT.Spacing.xl)
    }

    @ViewBuilder
    private var inputBar: some View {
        if let vm = viewModel {
            @Bindable var bindable = vm
            HStack(spacing: DT.Spacing.sm) {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(theme.gradient)
                TextField("添加今日任务，按 ⏎ 保存…", text: $bindable.draftTitle)
                    .textFieldStyle(.plain)
                    .focused($inputFocused)
                    .onSubmit { vm.addDraft() }
            }
            .padding(.horizontal, DT.Spacing.md)
            .padding(.vertical, DT.Spacing.sm + 2)
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: DT.Radius.md, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DT.Radius.md, style: .continuous)
                    .stroke(theme.primary.opacity(inputFocused ? 0.4 : 0.1), lineWidth: 0.5)
            )
            .floatingShadow()
        }
    }
}

private struct MITRowView: View {
    @Bindable var task: MITTask
    let theme: ModuleTheme
    let onToggle: () -> Void
    let onDelete: () -> Void
    @State private var hovering = false

    var body: some View {
        HStack(spacing: DT.Spacing.md) {
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(task.isDone ? theme.primary : Color.secondary.opacity(0.5),
                                lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                    if task.isDone {
                        Circle()
                            .fill(theme.gradient)
                            .frame(width: 20, height: 20)
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 28, height: 28)
                .contentShape(Rectangle())
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: task.isDone)
            }
            .buttonStyle(.plain)

            Text(task.title)
                .font(DT.Typography.body)
                .foregroundStyle(task.isDone ? Color.secondary : Color.primary)
                .strikethrough(task.isDone, color: .secondary)
                .lineLimit(2)

            Spacer()

            if hovering {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .transition(.opacity)
            }
        }
        .padding(.horizontal, DT.Spacing.sm)
        .padding(.vertical, DT.Spacing.sm + 2)
        .background(
            RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous)
                .fill(hovering ? Color.primary.opacity(0.04) : Color.clear)
        )
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
    }
}
