import WidgetKit
import SwiftUI
import SwiftData

struct TroopEntry: TimelineEntry {
    let date: Date
    let troops: [TroopWidgetData]
    let configuration: ConfigurationAppIntent
}

struct TroopWidgetData: Identifiable {
    let id: UUID
    let eventName: String
    let arrivalTime: Date
    let endTime: Date
    let city: String
    let costume: String
    let isConfirmed: Bool
    
    var isUpcoming: Bool {
        arrivalTime > Date()
    }
    
    var isActive: Bool {
        let now = Date()
        return arrivalTime <= now && endTime >= now
    }
    
    static var placeholder: TroopWidgetData {
        TroopWidgetData(
            id: UUID(),
            eventName: "Children's Hospital Visit",
            arrivalTime: Date().addingTimeInterval(3600 * 24),
            endTime: Date().addingTimeInterval(3600 * 27),
            city: "Dallas",
            costume: "TK-501",
            isConfirmed: true
        )
    }
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> TroopEntry {
        TroopEntry(
            date: Date(),
            troops: [.placeholder],
            configuration: ConfigurationAppIntent()
        )
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> TroopEntry {
        let troops = await loadTroops()
        return TroopEntry(date: Date(), troops: troops, configuration: configuration)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<TroopEntry> {
        let troops = await loadTroops()
        let entry = TroopEntry(date: Date(), troops: troops, configuration: configuration)
        
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }
    
    @MainActor
    private func loadTroops() async -> [TroopWidgetData] {
        do {
            let schema = Schema([Troop.self])
            let modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                groupContainer: .identifier("group.com.imperialdispatch.app")
            )
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            let descriptor = FetchDescriptor<Troop>(
                predicate: #Predicate { troop in
                    troop.endTime >= Date()
                },
                sortBy: [SortDescriptor(\.arrivalTime)]
            )
            
            let troops = try container.mainContext.fetch(descriptor)
            
            return troops.prefix(5).map { troop in
                TroopWidgetData(
                    id: troop.id,
                    eventName: troop.eventName,
                    arrivalTime: troop.arrivalTime,
                    endTime: troop.endTime,
                    city: troop.city,
                    costume: troop.costume,
                    isConfirmed: troop.isConfirmed
                )
            }
        } catch {
            return []
        }
    }
}

// MARK: - Widget Theme

enum WidgetTheme {
    static let background = Color(red: 0.04, green: 0.05, blue: 0.07)
    static let crimson = Color(red: 0.85, green: 0.15, blue: 0.11)
    static let alertRed = Color(red: 1.0, green: 0.23, blue: 0.19)
    static let holoGreen = Color(red: 0.30, green: 0.85, blue: 0.45)
    static let gold = Color(red: 0.90, green: 0.72, blue: 0.25)
    static let steel = Color(red: 0.55, green: 0.62, blue: 0.70)
    static let textSecondary = Color(red: 0.55, green: 0.60, blue: 0.66)
    static let border = Color(red: 0.20, green: 0.23, blue: 0.28)
    
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.07, blue: 0.10),
            Color(red: 0.02, green: 0.03, blue: 0.04)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

struct ImperialDispatchWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var widgetFamily
    
    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallWidgetView(troops: entry.troops)
        case .systemMedium:
            MediumWidgetView(troops: entry.troops)
        case .systemLarge:
            LargeWidgetView(troops: entry.troops)
        case .accessoryCircular:
            AccessoryCircularView(troops: entry.troops)
        case .accessoryRectangular:
            AccessoryRectangularView(troops: entry.troops)
        case .accessoryInline:
            AccessoryInlineView(troops: entry.troops)
        default:
            SmallWidgetView(troops: entry.troops)
        }
    }
}

struct WidgetHeader: View {
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 10))
                .foregroundColor(WidgetTheme.crimson)
            Text("IMPERIAL DISPATCH")
                .font(.system(size: 9, design: .monospaced, weight: .black))
                .tracking(1.5)
                .foregroundColor(.white)
            Spacer()
        }
    }
}

struct SmallWidgetView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            WidgetHeader()
            
            Rectangle()
                .fill(WidgetTheme.crimson)
                .frame(height: 1.5)
            
            if let nextTroop = troops.first {
                Spacer()
                
                Text(nextTroop.eventName)
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 8))
                    Text(nextTroop.arrivalTime.formatted(date: .abbreviated, time: .omitted))
                        .font(.system(size: 10, design: .monospaced))
                }
                .foregroundColor(WidgetTheme.textSecondary)
                
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 8))
                    Text(nextTroop.arrivalTime.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 10, design: .monospaced))
                }
                .foregroundColor(WidgetTheme.textSecondary)
                
                Spacer()
                
                HStack {
                    if nextTroop.isConfirmed {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(WidgetTheme.holoGreen)
                            .font(.system(size: 10))
                    }
                    
                    Spacer()
                    
                    Text(relativeTimeString(for: nextTroop))
                        .font(.system(size: 10, design: .monospaced, weight: .black))
                        .tracking(1)
                        .foregroundColor(nextTroop.isActive ? WidgetTheme.holoGreen : WidgetTheme.alertRed)
                }
            } else {
                Spacer()
                Text("NO DEPLOYMENTS")
                    .font(.system(size: 10, design: .monospaced, weight: .bold))
                    .foregroundColor(WidgetTheme.textSecondary)
                Spacer()
            }
        }
        .containerBackground(for: .widget) {
            WidgetTheme.backgroundGradient
        }
    }
    
    private func relativeTimeString(for troop: TroopWidgetData) -> String {
        if troop.isActive {
            return "ACTIVE"
        }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
        if days == 0 {
            return "TODAY"
        } else if days == 1 {
            return "T-1 DAY"
        } else {
            return "T-\(days)D"
        }
    }
}

struct MediumWidgetView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                WidgetHeader()
                Text("DEPLOYMENTS")
                    .font(.system(size: 8, design: .monospaced, weight: .medium))
                    .tracking(1)
                    .foregroundColor(WidgetTheme.textSecondary)
            }
            
            Rectangle()
                .fill(WidgetTheme.crimson)
                .frame(height: 1.5)
            
            if troops.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    Text("NO DEPLOYMENTS LOGGED")
                        .font(.system(size: 11, design: .monospaced, weight: .bold))
                        .foregroundColor(WidgetTheme.textSecondary)
                    Spacer()
                }
                Spacer()
            } else {
                ForEach(troops.prefix(2)) { troop in
                    HStack(spacing: 8) {
                        Rectangle()
                            .fill(troop.isActive ? WidgetTheme.holoGreen : WidgetTheme.crimson)
                            .frame(width: 3, height: 28)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(troop.eventName)
                                .font(.system(size: 12, design: .monospaced, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            
                            HStack(spacing: 6) {
                                Text(troop.arrivalTime.formatted(date: .abbreviated, time: .shortened))
                                    .font(.system(size: 9, design: .monospaced))
                                
                                if !troop.city.isEmpty {
                                    Text("//")
                                        .font(.system(size: 9, design: .monospaced))
                                    Text(troop.city.uppercased())
                                        .font(.system(size: 9, design: .monospaced))
                                }
                            }
                            .foregroundColor(WidgetTheme.textSecondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            if troop.isConfirmed {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(WidgetTheme.holoGreen)
                                    .font(.system(size: 9))
                            }
                            Text(relativeTimeString(for: troop))
                                .font(.system(size: 9, design: .monospaced, weight: .black))
                                .tracking(0.5)
                                .foregroundColor(troop.isActive ? WidgetTheme.holoGreen : WidgetTheme.alertRed)
                        }
                    }
                }
            }
        }
        .containerBackground(for: .widget) {
            WidgetTheme.backgroundGradient
        }
    }
    
    private func relativeTimeString(for troop: TroopWidgetData) -> String {
        if troop.isActive {
            return "ACTIVE"
        }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
        if days == 0 {
            return "TODAY"
        } else if days == 1 {
            return "T-1D"
        } else {
            return "T-\(days)D"
        }
    }
}

struct LargeWidgetView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                WidgetHeader()
                Text("STAR GARRISON // 501ST")
                    .font(.system(size: 8, design: .monospaced, weight: .medium))
                    .tracking(1)
                    .foregroundColor(WidgetTheme.textSecondary)
            }
            
            Rectangle()
                .fill(WidgetTheme.crimson)
                .frame(height: 1.5)
            
            if troops.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.largeTitle)
                            .foregroundColor(WidgetTheme.crimson.opacity(0.5))
                        Text("NO DEPLOYMENTS LOGGED")
                            .font(.system(size: 11, design: .monospaced, weight: .bold))
                            .foregroundColor(WidgetTheme.textSecondary)
                    }
                    Spacer()
                }
                Spacer()
            } else {
                ForEach(troops.prefix(4)) { troop in
                    TroopRowWidgetView(troop: troop)
                    if troop.id != troops.prefix(4).last?.id {
                        Divider().background(WidgetTheme.border)
                    }
                }
                
                if troops.count > 4 {
                    Spacer()
                    HStack {
                        Spacer()
                        Text("+\(troops.count - 4) MORE IN QUEUE")
                            .font(.system(size: 9, design: .monospaced, weight: .medium))
                            .foregroundColor(WidgetTheme.textSecondary)
                    }
                }
            }
        }
        .containerBackground(for: .widget) {
            WidgetTheme.backgroundGradient
        }
    }
}

struct TroopRowWidgetView: View {
    let troop: TroopWidgetData
    
    var body: some View {
        HStack(spacing: 10) {
            Rectangle()
                .fill(troop.isActive ? WidgetTheme.holoGreen : WidgetTheme.crimson)
                .frame(width: 3, height: 32)
            
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(troop.eventName)
                        .font(.system(size: 12, design: .monospaced, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    if troop.isConfirmed {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(WidgetTheme.holoGreen)
                            .font(.system(size: 9))
                    }
                }
                
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.system(size: 8))
                    Text(troop.arrivalTime.formatted(date: .abbreviated, time: .omitted))
                        .font(.system(size: 9, design: .monospaced))
                    
                    Image(systemName: "clock")
                        .font(.system(size: 8))
                    Text(troop.arrivalTime.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 9, design: .monospaced))
                    
                    if !troop.city.isEmpty {
                        Image(systemName: "mappin")
                            .font(.system(size: 8))
                        Text(troop.city.uppercased())
                            .font(.system(size: 9, design: .monospaced))
                            .lineLimit(1)
                    }
                }
                .foregroundColor(WidgetTheme.textSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 3) {
                Text(relativeTimeString(for: troop))
                    .font(.system(size: 10, design: .monospaced, weight: .black))
                    .tracking(0.5)
                    .foregroundColor(troop.isActive ? WidgetTheme.holoGreen : WidgetTheme.alertRed)
                
                if !troop.costume.isEmpty {
                    Text(troop.costume.uppercased())
                        .font(.system(size: 8, design: .monospaced, weight: .bold))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(WidgetTheme.crimson.opacity(0.2))
                        .foregroundColor(WidgetTheme.alertRed)
                        .cornerRadius(3)
                }
            }
        }
    }
    
    private func relativeTimeString(for troop: TroopWidgetData) -> String {
        if troop.isActive {
            return "ACTIVE"
        }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
        if days == 0 {
            return "TODAY"
        } else if days == 1 {
            return "T-1D"
        } else {
            return "T-\(days)D"
        }
    }
}

struct AccessoryCircularView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        if let nextTroop = troops.first {
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 2) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.caption)
                    Text(daysUntil(nextTroop))
                        .font(.system(size: 13, design: .monospaced, weight: .black))
                }
            }
        } else {
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "shield.lefthalf.filled")
                    .font(.title3)
            }
        }
    }
    
    private func daysUntil(_ troop: TroopWidgetData) -> String {
        if troop.isActive {
            return "NOW"
        }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
        if days == 0 {
            return "TDY"
        } else {
            return "T-\(days)"
        }
    }
}

struct AccessoryRectangularView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        if let nextTroop = troops.first {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.caption2)
                    Text("NEXT DEPLOYMENT")
                        .font(.system(size: 9, design: .monospaced, weight: .black))
                        .tracking(0.5)
                }
                
                Text(nextTroop.eventName)
                    .font(.system(.headline, design: .monospaced))
                    .lineLimit(1)
                
                Text(nextTroop.arrivalTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(.caption, design: .monospaced))
            }
        } else {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.caption2)
                    Text("IMPERIAL DISPATCH")
                        .font(.system(size: 9, design: .monospaced, weight: .black))
                        .tracking(0.5)
                }
                
                Text("No deployments")
                    .font(.system(.caption, design: .monospaced))
            }
        }
    }
}

struct AccessoryInlineView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        if let nextTroop = troops.first {
            Text("\(Image(systemName: "shield.lefthalf.filled")) \(nextTroop.eventName)")
        } else {
            Text("\(Image(systemName: "shield.lefthalf.filled")) No deployments")
        }
    }
}

struct ImperialDispatchWidget: Widget {
    let kind: String = "ImperialDispatchWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            ImperialDispatchWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Imperial Dispatch")
        .description("Monitor your upcoming 501st deployments.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

#Preview(as: .systemSmall) {
    ImperialDispatchWidget()
} timeline: {
    TroopEntry(date: .now, troops: [.placeholder], configuration: ConfigurationAppIntent())
}

#Preview(as: .systemMedium) {
    ImperialDispatchWidget()
} timeline: {
    TroopEntry(date: .now, troops: [.placeholder, TroopWidgetData(
        id: UUID(),
        eventName: "Comic Con",
        arrivalTime: Date().addingTimeInterval(3600 * 48),
        endTime: Date().addingTimeInterval(3600 * 56),
        city: "Dallas",
        costume: "Vader",
        isConfirmed: true
    )], configuration: ConfigurationAppIntent())
}

#Preview(as: .systemLarge) {
    ImperialDispatchWidget()
} timeline: {
    TroopEntry(date: .now, troops: [
        .placeholder,
        TroopWidgetData(id: UUID(), eventName: "Comic Con", arrivalTime: Date().addingTimeInterval(3600 * 48), endTime: Date().addingTimeInterval(3600 * 56), city: "Dallas", costume: "Vader", isConfirmed: true),
        TroopWidgetData(id: UUID(), eventName: "Birthday Party", arrivalTime: Date().addingTimeInterval(3600 * 72), endTime: Date().addingTimeInterval(3600 * 75), city: "Plano", costume: "TK-501", isConfirmed: false),
        TroopWidgetData(id: UUID(), eventName: "Movie Premiere", arrivalTime: Date().addingTimeInterval(3600 * 168), endTime: Date().addingTimeInterval(3600 * 172), city: "Frisco", costume: "TK-501", isConfirmed: true)
    ], configuration: ConfigurationAppIntent())
}
