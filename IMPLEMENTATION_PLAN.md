# MacOS Menu Bar Timer App - Implementation Plan

## Overview
Build a native Swift/SwiftUI macOS menu bar timer app with:
- 2-minute countdown timer
- Menu bar icon with popover UI
- Start/Stop buttons
- Global hotkey (Cmd+Shift+R) to reset timer
- Border flash effect when timer completes

## Tech Stack
- **Swift 5.9+** with **SwiftUI** for UI
- **AppKit** for menu bar (NSStatusBar) and window management
- **Combine** framework for reactive timer
- **Carbon API** for global hotkey (no permissions needed)

## Project Structure

```
mac-timer/
├── Package.swift                      # SPM manifest
├── Sources/
│   └── MacTimer/
│       ├── main.swift                 # App entry point
│       ├── AppDelegate.swift          # Menu bar setup
│       ├── Models/
│       │   └── TimerModel.swift       # Timer logic & state
│       ├── Views/
│       │   ├── MenuBarView.swift      # Popover UI (buttons, display)
│       │   └── ScreenFlashWindow.swift # Border flash overlay
│       └── Services/
│           ├── GlobalHotkeyManager.swift  # Hotkey registration
│           └── ScreenFlashService.swift   # Flash animation logic
├── Resources/
│   ├── Info.plist                     # Set LSUIElement = YES
│   └── Assets.xcassets/               # App icons (optional)
└── MacTimer.xcodeproj/                # Generated via SPM
```

## Implementation Steps

### Step 1: Initialize Swift Package
```bash
cd /Users/danylokaniev/study/mac-timer
swift package init --type executable --name MacTimer
```

Create proper structure for macOS app:
- Move/create source files in `Sources/MacTimer/`
- Create `Resources/` directory for Info.plist and assets
- Update `Package.swift` to include AppKit, SwiftUI resources

### Step 2: Configure Info.plist
Create `Resources/Info.plist`:
- Add `LSUIElement = YES` to hide dock icon and prevent default window

### Step 3: Create Package.swift
Configure SPM manifest with proper dependencies and resources:
- Platform: `.macOS(.v13)`
- Product: executable named "MacTimer"
- Dependencies: AppKit, SwiftUI (both included in platform)
- Resources: Include `Resources/Info.plist`

### Step 4: Menu Bar Foundation
**File: Sources/MacTimer/AppDelegate.swift**
- Implement `NSApplicationDelegate`
- Create `NSStatusItem` in `applicationDidFinishLaunching`
- Set menu bar icon (SF Symbol: "timer")
- Create `NSPopover` with `NSHostingController` hosting SwiftUI `MenuBarView`
- Show/hide popover on status item click

**File: Sources/MacTimer/main.swift**
- Create `NSApplication.shared`
- Set up AppDelegate
- Run application event loop
- No SwiftUI `@main` - use manual AppKit setup for menu bar only

**File: Sources/MacTimer/Views/MenuBarView.swift**
- SwiftUI view with:
  - Time remaining display (MM:SS format)
  - "Start" button → calls `timerModel.startTimer()`
  - "Stop" button → calls `timerModel.stopTimer()`
- Inject `@StateObject var timerModel: TimerModel`

### Step 5: Timer Logic
**File: Sources/MacTimer/Models/TimerModel.swift**
- `ObservableObject` class with:
  - `@Published var timeRemaining: TimeInterval = 120.0` (2 minutes)
  - `@Published var isRunning: Bool = false`
  - Use `Timer.publish(every: 0.1, on: .main, in: .common)` via Combine
  - Store start `Date()` to calculate elapsed time (prevents drift)
- Methods:
  - `startTimer()`: Begin countdown
  - `stopTimer()`: Cancel and reset to 120 seconds
  - `resetTimer()`: Reset to 120 (called by hotkey)
  - On completion (timeRemaining == 0): trigger screen flash

### Step 6: Global Hotkey
**File: Sources/MacTimer/Services/GlobalHotkeyManager.swift**
- Import Carbon framework
- Register Cmd+Shift+R using `RegisterEventHotKey()`:
  - keyCode: 15 (R key)
  - modifiers: `cmdKey | shiftKey`
- Create event handler callback that calls `timerModel.resetTimer()`
- Install handler with `GetEventDispatcherTarget()`

### Step 7: Screen Border Flash
**File: Sources/MacTimer/Views/ScreenFlashWindow.swift**
- Create transparent `NSWindow`:
  - `level: .screenSaver` (above all content)
  - `styleMask: .borderless`
  - `backgroundColor: .clear`, `isOpaque: false`
  - `ignoresMouseEvents: true`
- Position to cover entire screen (use `NSScreen.main?.frame`)
- Content: SwiftUI `Rectangle().stroke()` with thick border (10pt)
- Handle multiple screens if needed (`NSScreen.screens`)

**File: Sources/MacTimer/Services/ScreenFlashService.swift**
- Method: `showFlash()`
  - Create overlay window per screen
  - Animate border color: red → orange → yellow (3 pulses, 0.3s each)
  - Use SwiftUI `withAnimation(.easeInOut)`
  - Auto-remove windows after 2 seconds

### Step 8: Integration
- Connect timer completion to `ScreenFlashService.showFlash()`
- Pass `TimerModel` reference to `GlobalHotkeyManager`
- Test all interactions:
  - Start/stop from UI
  - Reset via Cmd+Shift+R hotkey
  - Border flash triggers correctly

### Step 9: Generate Xcode Project & Build
```bash
# Generate Xcode project from SPM
swift package generate-xcodeproj

# Build the app
xcodebuild -scheme MacTimer -configuration Debug
```

### Step 10: Assets & Polish (Optional)
- Add app icon to `Resources/Assets.xcassets/AppIcon.appiconset/`
- Add sound notification using `NSSound`

## Critical Files (in implementation order)

1. **Package.swift** - SPM manifest with platform and dependencies
2. **Resources/Info.plist** - Configure `LSUIElement = YES`
3. **Sources/MacTimer/Models/TimerModel.swift** - Core timer logic
4. **Sources/MacTimer/AppDelegate.swift** - Menu bar item and popover setup
5. **Sources/MacTimer/main.swift** - App entry point with AppDelegate setup
6. **Sources/MacTimer/Views/MenuBarView.swift** - UI with time display and buttons
7. **Sources/MacTimer/Services/GlobalHotkeyManager.swift** - Cmd+Shift+R hotkey
8. **Sources/MacTimer/Views/ScreenFlashWindow.swift** - Border flash window
9. **Sources/MacTimer/Services/ScreenFlashService.swift** - Flash animation orchestration

## Key Implementation Details

### Timer Accuracy
Store start time with `Date()` and calculate `timeRemaining = 120.0 - Date().timeIntervalSince(startTime)` to prevent drift.

### Hotkey Implementation
Carbon API approach avoids Accessibility permission prompts. Use pattern:
```swift
RegisterEventHotKey(keyCode, modifiers, hotkeyID, GetEventDispatcherTarget(), 0, &hotKeyRef)
```

### Border Flash Animation
Create window per screen, animate stroke color using SwiftUI:
```swift
Rectangle()
    .stroke(flashColor, lineWidth: 10)
    .animation(.easeInOut(duration: 0.3).repeatCount(3))
```

### Multiple Displays
Iterate `NSScreen.screens` and create one overlay window per display positioned at each screen's frame.

## Testing Checklist
- [ ] Menu bar icon appears, no dock icon
- [ ] Popover shows/hides on click
- [ ] Timer counts down accurately from 2:00
- [ ] Start/Stop buttons work correctly
- [ ] Cmd+Shift+R resets timer (test while running and stopped)
- [ ] Border flash appears on timer completion
- [ ] Flash visible on all connected displays
- [ ] No memory leaks (timer properly invalidated on stop)

## Build & Run Commands
```bash
cd /Users/danylokaniev/study/mac-timer

# Initialize SPM package
swift package init --type executable --name MacTimer

# After creating all source files, generate Xcode project
swift package generate-xcodeproj

# Build the app
xcodebuild -scheme MacTimer -configuration Debug -project MacTimer.xcodeproj

# Run the app (find the built binary)
open build/Debug/MacTimer.app
# OR
./build/Debug/MacTimer
```
