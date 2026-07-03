import WidgetKit
import AppIntents

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Star Garrison Troops"
    static var description = IntentDescription("Display your upcoming 501st troop events.")
    
    @Parameter(title: "Show Only Confirmed", default: false)
    var showOnlyConfirmed: Bool
    
    @Parameter(title: "Max Events to Show", default: 5)
    var maxEvents: Int
}
