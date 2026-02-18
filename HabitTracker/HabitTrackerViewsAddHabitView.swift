// Views/AddHabitView.swift
// HabitGrid – Sheet for creating or editing a habit

import SwiftUI
import SwiftData

struct AddHabitView: View {

    @Bindable var viewModel: HabitGridViewModel

    /// If non-nil we are editing; if nil we are creating.
    var habitToEdit: Habit?

    // ── Form state ───────────────────────────────────────────────────
    @State private var name:        String    = ""
    @State private var selectedHex: String    = SampleData.palette[0]
    @State private var habitType:   HabitType = .binary

    @Environment(\.dismiss) private var dismiss

    private var isEditing: Bool { habitToEdit != nil }
    private var isFormValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                ScrollView {
                    VStack(spacing: 24) {

                        // ── Name ──────────────────────────────────────
                        sectionCard("Name") {
                            TextField("e.g. Study 3h, 10K Steps…", text: $name)
                                .font(.system(size: 17, design: .rounded))
                                .padding()
                        }

                        // ── Type ──────────────────────────────────────
                        sectionCard("Type") {
                            Picker("Type", selection: $habitType) {
                                ForEach(HabitType.allCases, id: \.self) { t in
                                    Text(t == .binary ? "✅  Yes / No" : "🔢  Numeric")
                                        .tag(t)
                                }
                            }
                            .pickerStyle(.segmented)
                            .padding()
                        }

                        // ── Colour ────────────────────────────────────
                        sectionCard("Color") {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                                ForEach(SampleData.palette, id: \.self) { hex in
                                    colorSwatch(hex: hex)
                                }
                            }
                            .padding()
                        }

                        // ── Preview ───────────────────────────────────
                        sectionCard("Preview") {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color(hex: selectedHex) ?? .blue)
                                    .frame(width: 40, height: 40)
                                    .shadow(color: (Color(hex: selectedHex) ?? .blue).opacity(0.5), radius: 8)

                                Text(name.isEmpty ? "Habit name" : name)
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundStyle(name.isEmpty ? .secondary : .primary)

                                Spacer()

                                Label(habitType == .binary ? "Binary" : "Numeric",
                                      systemImage: habitType == .binary ? "checkmark.circle" : "number.circle")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding()
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(isEditing ? "Edit Habit" : "New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Add") { save() }
                        .disabled(!isFormValid)
                        .fontWeight(.semibold)
                }
            }
        }
        .onAppear(perform: populateIfEditing)
    }

    // MARK: - Sub-views

    @ViewBuilder
    private func sectionCard<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
                .padding(.bottom, 4)
            content()
                .glassCard(cornerRadius: 16, shadowRadius: 6)
        }
    }

    @ViewBuilder
    private func colorSwatch(hex: String) -> some View {
        let color    = Color(hex: hex) ?? .blue
        let selected = selectedHex == hex

        Circle()
            .fill(color)
            .frame(width: 36, height: 36)
            .overlay(
                Circle()
                    .strokeBorder(Color.white, lineWidth: selected ? 2.5 : 0)
            )
            .shadow(color: color.opacity(selected ? 0.6 : 0.2), radius: selected ? 8 : 4)
            .scaleEffect(selected ? 1.15 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: selected)
            .onTapGesture {
                HapticHelper.selection()
                selectedHex = hex
            }
    }

    // MARK: - Actions

    private func populateIfEditing() {
        guard let h = habitToEdit else { return }
        name        = h.name
        selectedHex = h.colorHex
        habitType   = h.habitType
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let h = habitToEdit {
            viewModel.updateHabit(h, name: trimmed, colorHex: selectedHex, type: habitType)
        } else {
            viewModel.addHabit(name: trimmed, colorHex: selectedHex, type: habitType)
        }
        HapticHelper.notification(.success)
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    let container = SampleData.previewContainer
    let vm        = HabitGridViewModel(modelContext: container.mainContext)
    return AddHabitView(viewModel: vm)
        .modelContainer(container)
}
