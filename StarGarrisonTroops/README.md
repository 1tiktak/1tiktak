# Star Garrison Troops

An iOS app for managing your 501st Legion Star Garrison troop appearances. Track events, manage schedules, and view upcoming troops right from your home screen with iOS widgets.

## Features

### Main App
- **Troop Management**: Add, edit, and delete troop events
- **Event Details**: Track event name, description, address, arrival/end times
- **Costume Tracking**: Record which costume you'll be wearing
- **Confirmation Status**: Mark troops as confirmed or pending
- **Smart Filtering**: Filter by all, upcoming, past, or confirmed troops
- **Search**: Quickly find troops by name, description, or location
- **Maps Integration**: Open event locations directly in Apple Maps

### iOS Widgets
- **Small Widget**: Shows your next upcoming troop
- **Medium Widget**: Displays next 2 troops with key details
- **Large Widget**: Shows up to 4 upcoming troops with full information
- **Lock Screen Widgets**: Circular, rectangular, and inline widgets for quick glances

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Installation

1. Clone this repository
2. Open `StarGarrisonTroops.xcodeproj` in Xcode
3. Select your development team in Signing & Capabilities
4. Build and run on your device or simulator

## App Group Configuration

The app uses an App Group (`group.com.stargarrison.troops`) to share data between the main app and the widget extension. When setting up code signing:

1. Enable "App Groups" capability for both the main app and widget extension
2. Create or select the app group: `group.com.stargarrison.troops`

## Usage

### Adding a Troop

1. Tap the + button in the top right
2. Fill in the event details:
   - **Event Name** (required): Name of the troop event
   - **Description**: Additional details about the event
   - **Confirmed**: Toggle if you've confirmed attendance
   - **Arrival/End Time**: When you need to arrive and when it ends
   - **Location**: Full address of the event
   - **Costume**: Which costume you'll be wearing (e.g., TK-501)
   - **Notes**: Any additional notes for yourself
3. Tap Save

### Viewing Troop Details

Tap on any troop in the list to see:
- Full event details
- Duration calculation
- Location with Maps link
- Costume and notes
- Quick actions to confirm/delete

### Using Widgets

1. Long-press on your home screen
2. Tap the + button
3. Search for "Star Garrison"
4. Choose your preferred widget size
5. Tap "Add Widget"

The widget automatically updates every 30 minutes with your latest troop data.

## Data Model

Each troop includes:
- `eventName`: Name of the event
- `eventDescription`: Detailed description
- `address`, `city`, `state`, `zipCode`: Location info
- `arrivalTime`: When to arrive
- `endTime`: When the event ends
- `costume`: Costume ID (e.g., TK-501, Vader)
- `notes`: Additional notes
- `isConfirmed`: Whether attendance is confirmed
- `createdAt`: When the troop was added

## Architecture

- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Apple's new persistence framework
- **WidgetKit**: Home screen and lock screen widgets
- **App Intents**: Widget configuration

## Project Structure

```
StarGarrisonTroops/
├── StarGarrisonTroops/
│   ├── StarGarrisonTroopsApp.swift    # App entry point
│   ├── Models/
│   │   └── Troop.swift                 # Data model
│   ├── Views/
│   │   ├── ContentView.swift           # Main list view
│   │   ├── TroopRowView.swift          # List row component
│   │   ├── TroopDetailView.swift       # Detail view
│   │   ├── AddTroopView.swift          # Add form
│   │   └── EditTroopView.swift         # Edit form
│   └── Assets.xcassets/                # App assets
├── StarGarrisonTroopsWidget/
│   ├── StarGarrisonTroopsWidget.swift  # Widget views
│   ├── StarGarrisonTroopsWidgetBundle.swift
│   ├── AppIntent.swift                 # Widget configuration
│   └── Info.plist
└── README.md
```

## Contributing

Feel free to submit issues and pull requests to improve the app!

## License

MIT License - feel free to use this for your garrison's needs.

---

**For the 501st Legion - Vader's Fist**

*"The 501st Legion is a worldwide Star Wars costuming organization comprised of and operated by Star Wars fans."*
