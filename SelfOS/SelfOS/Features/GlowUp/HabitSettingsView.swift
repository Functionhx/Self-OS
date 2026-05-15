import SwiftUI

struct HabitSettingsView: View {
    @Bindable var viewModel: GlowUpViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var newName: String = ""
    @State private var newIcon: String = HabitIconLibrary.all.first ?? "sun.max.fill"
    @State private var editingHabit: Habit?

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ScrollView {
                VStack(spacing: DT.Spacing.md) {
                    addSection
                    if !viewModel.habits.isEmpty {
                        listSection
                    }
                }
                .padding(DT.Spacing.lg)
            }
        }
        .background(.ultraThinMaterial)
        .sheet(item: $editingHabit) { habit in
            EditHabitSheet(habit: habit, viewModel: viewModel)
                .frame(minWidth: 320, minHeight: 220)
        }
    }

    private var header: some View {
        HStack {
            Text("管理习惯")
                .font(DT.Typography.headline)
            Spacer()
            Button("完成") { dismiss() }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
        }
        .padding(DT.Spacing.lg)
    }

    private var addSection: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: DT.Spacing.md) {
                Text("添加新习惯")
                    .font(DT.Typography.caption)
                    .foregroundStyle(.secondary)
                TextField("习惯名称（如：防晒）", text: $newName)
                    .textFieldStyle(.roundedBorder)
                IconPicker(selection: $newIcon)
                Button {
                    viewModel.add(name: newName, icon: newIcon)
                    newName = ""
                } label: {
                    Label("添加", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    private var listSection: some View {
        GlassPanel(padding: DT.Spacing.sm) {
            VStack(spacing: 2) {
                ForEach(viewModel.habits) { habit in
                    HStack(spacing: DT.Spacing.md) {
                        Image(systemName: habit.iconSystemName)
                            .frame(width: 24)
                            .foregroundStyle(.secondary)
                        Text(habit.name)
                        Spacer()
                        Button {
                            editingHabit = habit
                        } label: {
                            Image(systemName: "pencil")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                        Button {
                            viewModel.archive(habit)
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.red.opacity(0.8))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, DT.Spacing.sm)
                    .padding(.vertical, DT.Spacing.sm)
                }
            }
        }
    }
}

private struct EditHabitSheet: View {
    let habit: Habit
    @Bindable var viewModel: GlowUpViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var icon: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: DT.Spacing.md) {
            Text("编辑习惯")
                .font(DT.Typography.headline)
            TextField("名称", text: $name)
                .textFieldStyle(.roundedBorder)
            IconPicker(selection: $icon)
            Spacer()
            HStack {
                Button("取消") { dismiss() }
                Spacer()
                Button("保存") {
                    viewModel.update(habit, name: name, icon: icon)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(DT.Spacing.lg)
        .onAppear {
            name = habit.name
            icon = habit.iconSystemName
        }
    }
}

private struct IconPicker: View {
    @Binding var selection: String

    private let columns = [GridItem(.adaptive(minimum: 36), spacing: DT.Spacing.sm)]

    var body: some View {
        VStack(alignment: .leading, spacing: DT.Spacing.sm) {
            Text("图标")
                .font(DT.Typography.caption)
                .foregroundStyle(.secondary)
            LazyVGrid(columns: columns, spacing: DT.Spacing.sm) {
                ForEach(HabitIconLibrary.all, id: \.self) { name in
                    Button {
                        selection = name
                    } label: {
                        Image(systemName: name)
                            .font(.system(size: 16, weight: .medium))
                            .frame(width: 36, height: 36)
                            .foregroundStyle(selection == name ? Color.accentColor : Color.secondary)
                            .background(
                                RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous)
                                    .fill(selection == name ? Color.accentColor.opacity(0.15) : Color.clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: DT.Radius.sm, style: .continuous)
                                    .stroke(selection == name ? Color.accentColor : Color.secondary.opacity(0.2),
                                            lineWidth: selection == name ? 1.5 : 0.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

enum HabitIconLibrary {
    static let all: [String] = [
        "sun.max.fill",
        "drop.fill",
        "leaf.fill",
        "moon.stars.fill",
        "figure.run",
        "dumbbell.fill",
        "heart.fill",
        "book.fill",
        "pencil.tip",
        "cup.and.saucer.fill",
        "brain.head.profile",
        "bed.double.fill",
        "flame.fill",
        "sparkles",
        "face.smiling.fill",
        "music.note"
    ]
}
