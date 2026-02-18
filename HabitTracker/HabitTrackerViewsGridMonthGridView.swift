// Views/Grid/MonthGridView.swift
// HabitGrid – The scrollable month × habit grid with sticky header row

import SwiftUI
import SwiftData

struct MonthGridView: View {

    @Bindable var viewModel: HabitGridViewModel

    private let cellSpacing:  CGFloat = 6
    private let dayColWidth:  CGFloat = 30
    private let colWidth:     CGFloat = 34

    // Today's day-of-month (for highlighting)
    private var todayDay: Int {
        Calendar.current.component(.day, from: .now)
    }

    var body: some View {
        // Single horizontal ScrollView keeps header and grid columns aligned
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(spacing: 0) {

                // ── Header: day-col spacer + habit columns ────────────
                headerRow
                    .padding(.horizontal, 16)

                Divider()
                    .background(Color.white.opacity(0.2))
                    .padding(.vertical, 4)

                // ── Grid body (vertical scroll only) ──────────────────
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 3) {
                        ForEach(viewModel.daysInMonth, id: \.self) { day in
                            DayRowView(
                                day:         day,
                                habits:      viewModel.sortedHabits,
                                today:       todayDay,
                                viewModel:   viewModel
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
            }
        }
        // ── Numeric entry popover ─────────────────────────────────────
        .popover(
            isPresented: Binding(
                get:  { viewModel.numericEntryTarget != nil },
                set:  { if !$0 { viewModel.numericEntryTarget = nil } }
            )
        ) {
            numericPopover
        }
    }

    // MARK: - Header Row

    private var headerRow: some View {
        HStack(spacing: cellSpacing) {
            // Spacer to align with day column
            Spacer().frame(width: dayColWidth)

            ForEach(viewModel.sortedHabits) { habit in
                HabitColumnHeaderView(
                    habit:      habit,
                    streak:     viewModel.streak(for: habit),
                    completion: viewModel.completionRate(for: habit),
                    onDelete:   { viewModel.deleteHabit(habit) },
                    onEdit:     {
                        viewModel.editingHabit = habit
                        viewModel.isAddingHabit = true
                    }
                )
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Numeric Popover

    private var numericPopover: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let target = viewModel.numericEntryTarget {
                    // Habit name + color
                    HStack(spacing: 8) {
                        Circle()
                            .fill(target.habit.color)
                            .frame(width: 12, height: 12)
                        Text(target.habit.name)
                            .font(.headline.weight(.semibold))
                    }

                    Text(target.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    // Number field
                    TextField("Enter value", text: $viewModel.numericEntryText)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(.ultraThinMaterial)
                        )
                        .padding(.horizontal)

                    Button("Save") {
                        HapticHelper.completionFeedback()
                        viewModel.commitNumericEntry()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(target.habit.color)
                    .controlSize(.large)
                }
            }
            .padding()
            .navigationTitle("Log Value")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.numericEntryTarget = nil
                    }
                }
            }
        }
        .presentationDetents([.height(320)])
        .presentationCornerRadius(28)
    }
}

// MARK: - Preview

#Preview {
    let container = SampleData.previewContainer
    let vm        = HabitGridViewModel(modelContext: container.mainContext)
    return MonthGridView(viewModel: vm)
        .background(GradientBackground())
        .modelContainer(container)
}
