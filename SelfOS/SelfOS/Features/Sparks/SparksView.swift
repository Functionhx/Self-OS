import SwiftUI

struct SparksView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: SparksViewModel?

    private let theme: ModuleTheme = .sparks

    var body: some View {
        VStack(spacing: DT.Spacing.md) {
            ModuleHeader(
                theme: theme,
                title: "Sparks",
                subtitle: "捕捉一闪而过的灵感"
            )
            inputArea
            recentList
        }
        .onAppear {
            if viewModel == nil {
                viewModel = SparksViewModel(repository: env.sparkRepository)
            }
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
                        .frame(minHeight: 80, maxHeight: 140)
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
                        let isEmpty = vm.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        Button {
                            vm.saveDraft()
                        } label: {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 26))
                                .foregroundStyle(isEmpty
                                                 ? AnyShapeStyle(Color.secondary.opacity(0.4))
                                                 : AnyShapeStyle(theme.gradient))
                        }
                        .buttonStyle(.plain)
                        .disabled(isEmpty)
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
                            .font(.system(size: 32, weight: .light))
                            .foregroundStyle(theme.gradient)
                            .opacity(0.7)
                        Text("还没有灵感记录")
                            .font(DT.Typography.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DT.Spacing.lg)
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: DT.Spacing.sm) {
                        ForEach(vm.sparks) { spark in
                            SparkRowView(spark: spark, theme: theme, onDelete: { vm.delete(spark) })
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
    let theme: ModuleTheme
    let onDelete: () -> Void
    @State private var hovering = false

    var body: some View {
        GlassPanel(padding: DT.Spacing.md) {
            HStack(alignment: .top, spacing: DT.Spacing.md) {
                Capsule()
                    .fill(theme.gradient)
                    .frame(width: 3)
                VStack(alignment: .leading, spacing: 6) {
                    Text(spark.content)
                        .font(DT.Typography.body)
                        .lineLimit(4)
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
    }
}
