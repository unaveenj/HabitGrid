// Views/SettingsView.swift
// HabitGrid – App settings: reorder habits, export CSV, display preferences

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {

    @Bindable var viewModel: HabitGridViewModel
    @AppStorage("appTheme") private var appTheme: AppTheme = .system
    @State private var showDeleteAllAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                List {
                    // ── Appearance ──────────────────────────────────
                    Section {
                        Picker("Appearance", selection: $appTheme) {
                            ForEach(AppTheme.allCases) { theme in
                                Label(theme.rawValue, systemImage: theme.icon).tag(theme)
                            }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color.clear)
                        .listRowInsets(.init(top: 8, leading: 0, bottom: 8, trailing: 0))
                    } header: {
                        Text("Appearance")
                    }

                    // ── Habits ────────────────────────────────────────
                    Section {
                        ForEach(viewModel.sortedHabits) { habit in
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(habit.color)
                                    .frame(width: 12, height: 12)
                                Text(habit.name)
                                    .font(.system(size: 15, design: .rounded))
                                Spacer()
                                Text(habit.habitType == .binary ? "Yes/No" : "Numeric")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .onDelete { offsets in
                            viewModel.deleteHabits(at: offsets)
                        }
                    } header: {
                        Text("Habits")
                    }

                    // ── Export ────────────────────────────────────────
                    Section {
                        Button {
                            viewModel.prepareCSVExport()
                        } label: {
                            Label("Export to Files (CSV)", systemImage: "square.and.arrow.up")
                        }
                    } header: {
                        Text("Export")
                    }

                    // ── Danger zone ───────────────────────────────────
                    Section {
                        Button(role: .destructive) {
                            showDeleteAllAlert = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash")
                        }
                    } header: {
                        Text("Danger Zone")
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            // FileExporter – saves to Files / iCloud Drive
            .fileExporter(
                isPresented: $viewModel.isExporting,
                document:    viewModel.csvDocument,
                contentType: .commaSeparatedText,
                defaultFilename: viewModel.csvDocument?.filename ?? "HabitGrid.csv"
            ) { result in
                if case .failure(let err) = result {
                    print("Export error: \(err.localizedDescription)")
                }
            }
            .alert("Delete All Data?", isPresented: $showDeleteAllAlert) {
                Button("Delete", role: .destructive) { deleteAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently remove all habits and entries.")
            }
        }
    }

    // MARK: - Actions

    private func deleteAll() {
        let all = viewModel.sortedHabits
        all.forEach { viewModel.deleteHabit($0) }
        HapticHelper.notification(.warning)
    }
}

// MARK: - Preview

#Preview {
    let container = SampleData.previewContainer
    let vm        = HabitGridViewModel(modelContext: container.mainContext)
    return SettingsView(viewModel: vm)
        .modelContainer(container)
}
