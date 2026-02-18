// Views/ContentView.swift
// HabitGrid – Root view: glass tab bar + tab content

import SwiftUI
import SwiftData

// MARK: - Tab definition

private enum AppTab: Int, CaseIterable, Identifiable {
    case home, settings

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home:     return "Home"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .home:     return "square.grid.3x3.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

// MARK: - ContentView

struct ContentView: View {

    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: AppTab = .home
    @State private var viewModel: HabitGridViewModel?

    var body: some View {
        Group {
            if let vm = viewModel {
                mainContent(vm: vm)
            } else {
                ProgressView()
                    .onAppear { viewModel = HabitGridViewModel(modelContext: modelContext) }
            }
        }
    }

    // MARK: - Main content

    @ViewBuilder
    private func mainContent(vm: HabitGridViewModel) -> some View {
        ZStack(alignment: .bottom) {
            // ── Tab content ──────────────────────────────────────────
            Group {
                switch selectedTab {
                case .home:     HomeView(viewModel: vm)
                case .settings: SettingsView(viewModel: vm)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Add padding so grid doesn't hide behind tab bar
            .padding(.bottom, 80)

            // ── Glass tab bar ────────────────────────────────────────
            glassTabBar
        }
        .ignoresSafeArea(edges: .bottom)
        .sheet(
            isPresented: Binding(
                get: { vm.isAddingHabit },
                set: { vm.isAddingHabit = $0 }
            ),
            onDismiss: {
                vm.editingHabit = nil
                vm.fetchAll()
            }
        ) {
            AddHabitView(viewModel: vm, habitToEdit: vm.editingHabit)
        }
    }

    // MARK: - Glass tab bar

    private var glassTabBar: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                tabBarItem(tab: tab)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, max(safeAreaBottom, 8))
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: -4)
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.4), .white.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                )
        )
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func tabBarItem(tab: AppTab) -> some View {
        let isSelected = selectedTab == tab

        Button {
            HapticHelper.selection()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(Color.accentColor.opacity(0.15))
                            .frame(width: 44, height: 30)
                    }

                    Image(systemName: tab.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                        .scaleEffect(isSelected ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                }

                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular, design: .rounded))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Safe area helper

    private var safeAreaBottom: CGFloat {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
            .keyWindow?.safeAreaInsets.bottom ?? 0
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .modelContainer(SampleData.previewContainer)
}
