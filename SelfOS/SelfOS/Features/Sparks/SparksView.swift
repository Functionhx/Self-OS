import SwiftUI

struct SparksView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: SparksViewModel?

    var body: some View {
        VStack(spacing: DT.Spacing.md) {
            header
            inputArea
            recentList
        }
        .onAppear {
            if viewModel == nil {
                viewModel = SparksViewModel(repository: env.sparkRepository)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Sparks")
                    .font(DT.Typography.headline)
                Text("捕捉一闪而过的灵感")
                    .font(DT.Typography.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private var inputArea: some View {
        if let vm = viewModel {
            @Bindable var bindable = vm
            GlassPanel(padding: DT.Spacing.sm) {
                VStack(alignment: .trailing, spacing: DT.Spacing.xs) {
                    TextEditor(text: $bindable.draft)
                        .font(DT.Typography.body)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 72, maxHeight: 120)
                        .overlay(alignment: .topLeading) {
                            if vm.draft.isEmpty {
                                Text("写下一个想法…")
                                    .foregroundStyle(.tertiary)
                                    .font(DT.Typography.body)
                                    .padding(.top, 8)
                                    .padding(.leading, 5)
                                    .allowsHitTesting(false)
                            }
                        }
                    HStack {
                        Text("⌘⏎ 保存")
                            .font(DT.Typography.caption)
                            .foregroundStyle(.tertiary)
                        Spacer()
                        Button {
                            vm.saveDraft()
                        } label: {
                            Label("保存", systemImage: "arrow.up.circle.fill")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 22))
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(vm.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                         ? Color.secondary.opacity(0.5)
                                         : Color.accentColor)
                        .disabled(vm.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .keyboardShortcut(.return, modifiers: .command)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var recentList: some View {
        if let vm = viewModel {
            if vm.sparks.isEmpty {
                GlassPanel {
                    VStack(spacing: DT.Spacing.sm) {
                        Image(systemName: "lightbulb")
                            .font(.system(size: 28, weight: .light))
                            .foregroundStyle(.tertiary)
                        Text("还没有灵感记录")
                            .font(DT.Typography.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DT.Spacing.md)
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: DT.Spacing.sm) {
                        ForEach(vm.sparks) { spark in
                            SparkRowView(spark: spark, onDelete: { vm.delete(spark) })
                        }
                    }
                }
                .frame(maxHeight: .infinity)
            }
        }
    }
}

private struct SparkRowView: View {
    let spark: Spark
    let onDelete: () -> Void
    @State private var hovering = false

    var body: some View {
        GlassPanel(padding: DT.Spacing.md) {
            HStack(alignment: .top, spacing: DT.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(spark.content)
                        .font(DT.Typography.body)
                        .lineLimit(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(RelativeTimeFormatter.string(from: spark.createdAt))
                        .font(DT.Typography.caption)
                        .foregroundStyle(.tertiary)
                }
                if hovering {
                    Button(action: onDelete) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity)
                }
            }
        }
        .onHover { hovering = $0 }
        .animation(.easeInOut(duration: 0.15), value: hovering)
    }
}
