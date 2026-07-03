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
                groupContainer: .identifier("group.com.stargarrison.troops")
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

struct StarGarrisonTroopsWidgetEntryView: View {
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

struct SmallWidgetView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "person.3.fill")
                    .font(.caption)
                Text("STAR GARRISON")
                    .font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(.secondary)
            
            if let nextTroop = troops.first {
                Spacer()
                
                Text(nextTroop.eventName)
                    .font(.headline)
                    .fontWeight(.bold)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                    Text(nextTroop.arrivalTime.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption2)
                }
                .foregroundStyle(.secondary)
                
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption2)
                    Text(nextTroop.arrivalTime.formatted(date: .omitted, time: .shortened))
                        .font(.caption2)
                }
                .foregroundStyle(.secondary)
                
                Spacer()
                
                HStack {
                    if nextTroop.isConfirmed {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                            .font(.caption2)
                    }
                    
                    Spacer()
                    
                    Text(relativeTimeString(for: nextTroop))
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(nextTroop.isActive ? .green : .blue)
                }
            } else {
                Spacer()
                Text("No upcoming troops")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
    
    private func relativeTimeString(for troop: TroopWidgetData) -> String {
        if troop.isActive {
            return "NOW"
        }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Tomorrow"
        } else {
            return "In \(days) days"
        }
    }
}

struct MediumWidgetView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "person.3.fill")
                    .font(.caption)
                Text("STAR GARRISON")
                    .font(.system(size: 10, weight: .bold))
                Spacer()
                Text("UPCOMING TROOPS")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            
            if troops.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    Text("No upcoming troops")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                Spacer()
            } else {
                ForEach(troops.prefix(2)) { troop in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(troop.isActive ? Color.green : Color.blue)
                            .frame(width: 8, height: 8)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(troop.eventName)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .lineLimit(1)
                            
                            HStack(spacing: 8) {
                                Text(troop.arrivalTime.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption2)
                                
                                if !troop.city.isEmpty {
                                    Text("•")
                                        .font(.caption2)
                                    Text(troop.city)
                                        .font(.caption2)
                                }
                            }
                            .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            if troop.isConfirmed {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.green)
                                    .font(.caption)
                            }
                            Text(relativeTimeString(for: troop))
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundColor(troop.isActive ? .green : .blue)
                        }
                    }
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
    
    private func relativeTimeString(for troop: TroopWidgetData) -> String {
        if troop.isActive {
            return "NOW"
        }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Tomorrow"
        } else {
            return "\(days)d"
        }
    }
}

struct LargeWidgetView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "person.3.fill")
                    .font(.subheadline)
                Text("STAR GARRISON")
                    .font(.system(size: 12, weight: .bold))
                Spacer()
                Text("UPCOMING TROOPS")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            
            Divider()
            
            if troops.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text("No upcoming troops")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                Spacer()
            } else {
                ForEach(troops.prefix(4)) { troop in
                    TroopRowWidgetView(troop: troop)
                    if troop.id != troops.prefix(4).last?.id {
                        Divider()
                    }
                }
                
                if troops.count > 4 {
                    Spacer()
                    HStack {
                        Spacer()
                        Text("+\(troops.count - 4) more")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct TroopRowWidgetView: View {
    let troop: TroopWidgetData
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(troop.isActive ? Color.green : Color.blue)
                .frame(width: 10, height: 10)
            
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(troop.eventName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .lineLimit(1)
                    
                    if troop.isConfirmed {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                            .font(.caption2)
                    }
                }
                
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.system(size: 9))
                    Text(troop.arrivalTime.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption2)
                    
                    Image(systemName: "clock")
                        .font(.system(size: 9))
                    Text(troop.arrivalTime.formatted(date: .omitted, time: .shortened))
                        .font(.caption2)
                    
                    if !troop.city.isEmpty {
                        Image(systemName: "mappin")
                            .font(.system(size: 9))
                        Text(troop.city)
                            .font(.caption2)
                            .lineLimit(1)
                    }
                }
                .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(relativeTimeString(for: troop))
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(troop.isActive ? .green : .blue)
                
                if !troop.costume.isEmpty {
                    Text(troop.costume)
                        .font(.system(size: 9))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.15))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }
            }
        }
    }
    
    private func relativeTimeString(for troop: TroopWidgetData) -> String {
        if troop.isActive {
            return "NOW"
        }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Tomorrow"
        } else if days < 7 {
            return "In \(days) days"
        } else {
            let weeks = days / 7
            return weeks == 1 ? "1 week" : "\(weeks) weeks"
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
                    Image(systemName: "person.3.fill")
                        .font(.caption)
                    Text(daysUntil(nextTroop))
                        .font(.system(size: 14, weight: .bold))
                }
            }
        } else {
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "person.3.fill")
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
            return "Today"
        } else {
            return "\(days)d"
        }
    }
}

struct AccessoryRectangularView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        if let nextTroop = troops.first {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: "person.3.fill")
                        .font(.caption2)
                    Text("NEXT TROOP")
                        .font(.system(size: 9, weight: .bold))
                }
                
                Text(nextTroop.eventName)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(nextTroop.arrivalTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
            }
        } else {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: "person.3.fill")
                        .font(.caption2)
                    Text("STAR GARRISON")
                        .font(.system(size: 9, weight: .bold))
                }
                
                Text("No upcoming troops")
                    .font(.caption)
            }
        }
    }
}

struct AccessoryInlineView: View {
    let troops: [TroopWidgetData]
    
    var body: some View {
        if let nextTroop = troops.first {
            Text("\(Image(systemName: "person.3.fill")) \(nextTroop.eventName)")
        } else {
            Text("\(Image(systemName: "person.3.fill")) No troops")
        }
    }
}

struct StarGarrisonTroopsWidget: Widget {
    let kind: String = "StarGarrisonTroopsWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            StarGarrisonTroopsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Star Garrison Troops")
        .description("View your upcoming 501st troop events.")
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
    StarGarrisonTroopsWidget()
} timeline: {
    TroopEntry(date: .now, troops: [.placeholder], configuration: ConfigurationAppIntent())
}

#Preview(as: .systemMedium) {
    StarGarrisonTroopsWidget()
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
    StarGarrisonTroopsWidget()
} timeline: {
    TroopEntry(date: .now, troops: [
        .placeholder,
        TroopWidgetData(id: UUID(), eventName: "Comic Con", arrivalTime: Date().addingTimeInterval(3600 * 48), endTime: Date().addingTimeInterval(3600 * 56), city: "Dallas", costume: "Vader", isConfirmed: true),
        TroopWidgetData(id: UUID(), eventName: "Birthday Party", arrivalTime: Date().addingTimeInterval(3600 * 72), endTime: Date().addingTimeInterval(3600 * 75), city: "Plano", costume: "TK-501", isConfirmed: false),
        TroopWidgetData(id: UUID(), eventName: "Movie Premiere", arrivalTime: Date().addingTimeInterval(3600 * 168), endTime: Date().addingTimeInterval(3600 * 172), city: "Frisco", costume: "TK-501", isConfirmed: true)
    ], configuration: ConfigurationAppIntent())
}
