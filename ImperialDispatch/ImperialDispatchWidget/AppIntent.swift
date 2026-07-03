import WidgetKit
import AppIntents

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Imperial Dispatch"
    static var description = IntentDescription("Display your upcoming 501st deployments.")
    
    @Parameter(title: "Show Only Confirmed", default: false)
    var showOnlyConfirmed: Bool
    
    @Parameter(title: "Max Deployments to Show", default: 5)
    var maxEvents: Int
}
