# Imperial Dispatch

A dark, Imperial-themed iOS app for managing your 501st Legion Star Garrison troop deployments. Track events, manage mission schedules, and monitor upcoming deployments right from your home screen with iOS widgets.

*"Peace through superior troop logistics."*

## Features

### Main App
- **Deployment Management**: Log, amend, and erase troop deployments
- **Mission Details**: Track operation name, mission brief, coordinates (address), arrival/end times
- **Loadout Tracking**: Record which armor/costume you'll be wearing (e.g., TK-501, Vader)
- **Confirmation Status**: Mark deployments as confirmed or pending
- **Smart Filtering**: Filter by all, active, archive, or confirmed deployments
- **Search**: Quickly find deployments by name, brief, or location
- **Navigation**: Open target coordinates directly in Apple Maps

### Imperial Design
- Dark command-console aesthetic with near-black backgrounds
- Imperial crimson accents and stark white monospaced typography
- Military-style countdown timers ("T-3 DAYS")
- Status stripes: crimson for pending, hologram green for active operations

### iOS Widgets
- **Small Widget**: Your next deployment at a glance
- **Medium Widget**: Next 2 deployments with key details
- **Large Widget**: Up to 4 upcoming deployments with full intel
- **Lock Screen Widgets**: Circular, rectangular, and inline widgets

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Installation

1. Clone this repository
2. Open `ImperialDispatch.xcodeproj` in Xcode
3. Select your development team in Signing & Capabilities
4. Build and run on your device or simulator

## App Group Configuration

The app uses an App Group (`group.com.imperialdispatch.app`) to share data between the main app and the widget extension. When setting up code signing:

1. Enable "App Groups" capability for both the main app and widget extension
2. Create or select the app group: `group.com.imperialdispatch.app`

## Usage

### Logging a Deployment

1. Tap the + button in the top right
2. Fill in the mission details:
   - **Operation Name** (required): Name of the troop event
   - **Mission Brief**: Additional details about the event
   - **Attendance Confirmed**: Toggle if you've confirmed attendance
   - **Arrival/End Time**: Your mission window
   - **Target Coordinates**: Full address of the event
   - **Armor/Costume**: Which costume you'll be wearing (e.g., TK-501)
   - **Field Notes**: Any additional notes for yourself
3. Tap TRANSMIT

### Deployment Brief

Tap any deployment in the list to view:
- Full operation details and status
- Mission window with duration calculation
- Target coordinates with navigation link
- Loadout and field notes
- Quick actions to confirm or erase

### Using Widgets

1. Long-press on your home screen
2. Tap the + button
3. Search for "Imperial Dispatch"
4. Choose your preferred widget size
5. Tap "Add Widget"

The widget automatically updates every 30 minutes with your latest deployment data.

## Architecture

- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Apple's persistence framework
- **WidgetKit**: Home screen and lock screen widgets
- **App Intents**: Widget configuration

## Project Structure

```
ImperialDispatch/
├── ImperialDispatch/
│   ├── ImperialDispatchApp.swift       # App entry point
│   ├── Models/
│   │   └── Troop.swift                 # Data model
│   ├── Theme/
│   │   └── ImperialTheme.swift         # Imperial design system
│   ├── Views/
│   │   ├── ContentView.swift           # Main deployment list
│   │   ├── TroopRowView.swift          # List row component
│   │   ├── TroopDetailView.swift       # Deployment brief
│   │   ├── AddTroopView.swift          # Log deployment form
│   │   └── EditTroopView.swift         # Amend deployment form
│   └── Assets.xcassets/                # App assets
├── ImperialDispatchWidget/
│   ├── ImperialDispatchWidget.swift    # Widget views
│   ├── ImperialDispatchWidgetBundle.swift
│   ├── AppIntent.swift                 # Widget configuration
│   └── Info.plist
└── README.md
```

## License

MIT License - feel free to use this for your garrison's needs.

---

**For the 501st Legion - Vader's Fist**

*"The 501st Legion is a worldwide Star Wars costuming organization comprised of and operated by Star Wars fans."*
