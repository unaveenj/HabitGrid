// Views/HomeView.swift
// HabitGrid – The main "Home" tab: header + month grid + glass tab bar

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct HomeView: View {

    @Bindable var viewModel: HabitGridViewModel

    var body: some View {
        ZStack(alignment: .top) {
            GradientBackground()

            VStack(spacing: 0) {
                // ── Glass header ──────────────────────────────────────
                headerBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // ── Grid ──────────────────────────────────────────────
                MonthGridView(viewModel: viewModel)
                    .padding(.top, 8)
            }
        }
        // File export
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
    }

    // MARK: - Header bar

    private var headerBar: some View {
        HStack(spacing: 0) {

            // App title
            VStack(alignment: .leading, spacing: 2) {
                Text("HabitGrid")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.accentColor, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text(viewModel.monthTitle)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Month navigation
            HStack(spacing: 4) {
                navButton(icon: "chevron.left",  action: viewModel.previousMonth)
                navButton(icon: "chevron.right", action: viewModel.nextMonth)

                // Export
                Button {
                    HapticHelper.impact(.medium)
                    viewModel.prepareCSVExport()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.ultraThinMaterial))
                }

                // Add habit
                Button {
                    HapticHelper.impact(.medium)
                    viewModel.editingHabit  = nil
                    viewModel.isAddingHabit = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .bold))
                        .frame(width: 36, height: 36)
                        .background(
                            Circle()
                                .fill(Color.accentColor)
                                .shadow(color: .accentColor.opacity(0.4), radius: 6)
                        )
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassCard(cornerRadius: 20, shadowRadius: 8)
    }

    @ViewBuilder
    private func navButton(icon: String, action: @escaping () -> Void) -> some View {
        Button {
            HapticHelper.selection()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 32, height: 32)
                .background(Circle().fill(.ultraThinMaterial))
        }
    }
}

// MARK: - Preview

#Preview {
    let container = SampleData.previewContainer
    let vm        = HabitGridViewModel(modelContext: container.mainContext)
    return HomeView(viewModel: vm)
        .modelContainer(container)
}
