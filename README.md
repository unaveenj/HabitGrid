<p align="center">
  <img src="habitrackericon.png" width="120" alt="HabitGrid App Icon" />
</p>

<h1 align="center">HabitGrid</h1>

<p align="center">
  A native iOS habit tracking app built with SwiftUI and SwiftData.<br/>
  Track daily habits with a visual monthly grid, monitor streaks, and export data to CSV.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17.0%2B-blue" alt="iOS 17+" />
  <img src="https://img.shields.io/badge/Swift-5.9-orange" alt="Swift 5.9" />
  <img src="https://img.shields.io/badge/SwiftUI-5-purple" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/SwiftData-Persistence-green" alt="SwiftData" />
</p>

---

## Screenshots

<p align="center">
  <img src="v1.jpeg" width="280" alt="Home - Monthly Grid View" />
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="v1-2.jpeg" width="280" alt="Settings View" />
</p>

<p align="center">
  <em>Monthly habit grid with completion rings</em>
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <em>Settings with appearance toggle</em>
</p>

---

## Features

- **Monthly Grid View** — Visual calendar grid showing all habits across days of the month
- **Two Habit Types** — Binary (yes/no) and numeric (steps, pages, minutes, etc.)
- **Completion Percentage** — Ring progress indicator shows % completion per habit for the month
- **Streak Tracking** — Consecutive day streaks calculated per habit
- **CSV Export** — Export habit data via the Files app
- **Completion Feedback** — Satisfying haptic + sound effect when checking off a habit to reinforce the accomplishment
- **Appearance Settings** — Switch between Light, Dark, or System theme from Settings
- **Glass Morphism UI** — Frosted glass card design with subtle borders and shadows

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Getting Started

1. Clone the repository
2. Open `HabitTracker.xcodeproj` in Xcode
3. Select an iOS simulator or device
4. Build and run (Cmd+R)

No external dependencies are required.

## Usage

| Action | How |
|--------|-----|
| **Add a habit** | Tap the **+** button in the Home header |
| **Track completion** | Tap a cell in the grid to toggle (binary) or enter a value (numeric) |
| **Navigate months** | Use the chevron arrows in the header |
| **Edit/delete habits** | Long-press a column header for options |
| **Change appearance** | Go to Settings > Appearance to choose Light, Dark, or System theme |
| **Export data** | Use the export button in Settings |

## Architecture

The app follows the **MVVM** pattern:

- **Models** — `Habit` and `HabitEntry` are SwiftData `@Model` classes. Habits store a type (binary/numeric), color hex, and display order. Entries record a value per habit per day.
- **ViewModel** — `HabitGridViewModel` is an `@Observable` class that owns all business logic: CRUD operations, month navigation, streak/completion calculations, and CSV generation.
- **Views** — Pure SwiftUI views that bind to the ViewModel. The root `ContentView` provides a custom glass tab bar with two tabs (Home, Settings).

Data is persisted locally using **SwiftData** with automatic on-disk storage.

## Project Structure

```
HabitTracker/
├── HabitTrackerHabitTrackerApp.swift        # @main entry point (SwiftData container)
├── HabitTrackerContentView.swift            # Root view with glass tab bar (Home + Settings)
│
├── Models
│   ├── HabitTrackerModelsHabit.swift        # Habit, HabitEntry, Color+hex extension
│   └── HabitTrackerModelsSampleData.swift   # Preview container with seeded data
│
├── ViewModels
│   └── HabitTrackerViewModelsHabitGridViewModel.swift  # Central state & business logic
│
├── Views
│   ├── HabitTrackerViewsHomeView.swift              # Home tab (header + grid)
│   ├── HabitTrackerViewsSettingsView.swift          # Settings, appearance, export
│   ├── HabitTrackerViewsAddHabitView.swift          # Create/edit habit sheet
│   ├── Grid/
│   │   ├── HabitTrackerViewsGridMonthGridView.swift         # Scrollable month grid
│   │   ├── HabitTrackerViewsGridDayRowView.swift            # Single day row
│   │   ├── HabitTrackerViewsGridGridCellView.swift          # Day x habit cell
│   │   └── HabitTrackerViewsGridHabitColumnHeaderView.swift # Column header + ring
│   └── Components/
│       └── HabitTrackerViewsComponentsGlassCard.swift       # Glass card modifier
│
└── Utilities
    ├── HabitTrackerUtilitiesCSVDocument.swift    # FileDocument for CSV export
    └── HabitTrackerUtilitiesHapticHelper.swift   # Haptic + sound feedback
```

## License

This project is for personal/educational use.
