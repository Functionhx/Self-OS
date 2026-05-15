import SwiftUI

struct FocusView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: FocusViewModel?
    @FocusState private var inputFocused: Bool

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
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("今日聚焦")
                        .font(DT.Typography.headline)
                    Text(progressText(vm: vm))
                        .font(DT.Typography.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
    }

    private func progressText(vm: FocusViewModel) -> String {
        if vm.totalCount == 0 {
            return "还没有任务，先添加一条"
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
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(.tertiary)
            Text("今天最重要的事是什么？")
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
                    .foregroundStyle(.tertiary)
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
                    .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
            )
        }
    }
}

private struct MITRowView: View {
    let task: MITTask
    let onToggle: () -> Void
    let onDelete: () -> Void
    @State private var hovering = false

    var body: some View {
        HStack(spacing: DT.Spacing.md) {
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(task.isDone ? Color.accentColor : Color.secondary.opacity(0.5),
                                lineWidth: 1.5)
                        .frame(width: 18, height: 18)
                    if task.isDone {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color.accentColor)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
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
        .padding(.vertical, DT.Spacing.sm)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .animation(.easeInOut(duration: 0.15), value: hovering)
    }
}
