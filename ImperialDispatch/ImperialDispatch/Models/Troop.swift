import Foundation
import SwiftData

@Model
final class Troop {
    var id: UUID
    var eventName: String
    var eventDescription: String
    var address: String
    var city: String
    var state: String
    var zipCode: String
    var arrivalTime: Date
    var endTime: Date
    var costume: String
    var notes: String
    var isConfirmed: Bool
    var createdAt: Date
    
    init(
        eventName: String = "",
        eventDescription: String = "",
        address: String = "",
        city: String = "",
        state: String = "",
        zipCode: String = "",
        arrivalTime: Date = Date(),
        endTime: Date = Date().addingTimeInterval(3600 * 3),
        costume: String = "",
        notes: String = "",
        isConfirmed: Bool = false
    ) {
        self.id = UUID()
        self.eventName = eventName
        self.eventDescription = eventDescription
        self.address = address
        self.city = city
        self.state = state
        self.zipCode = zipCode
        self.arrivalTime = arrivalTime
        self.endTime = endTime
        self.costume = costume
        self.notes = notes
        self.isConfirmed = isConfirmed
        self.createdAt = Date()
    }
    
    var fullAddress: String {
        var parts: [String] = []
        if !address.isEmpty { parts.append(address) }
        if !city.isEmpty { parts.append(city) }
        if !state.isEmpty { parts.append(state) }
        if !zipCode.isEmpty { parts.append(zipCode) }
        return parts.joined(separator: ", ")
    }
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(arrivalTime)
    }
    
    var durationFormatted: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 && minutes > 0 {
            return "\(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h"
        } else {
            return "\(minutes)m"
        }
    }
    
    var isUpcoming: Bool {
        arrivalTime > Date()
    }
    
    var isPast: Bool {
        endTime < Date()
    }
    
    var isActive: Bool {
        let now = Date()
        return arrivalTime <= now && endTime >= now
    }
}

extension Troop {
    static var preview: Troop {
        Troop(
            eventName: "Children's Hospital Visit",
            eventDescription: "Visiting kids at the local children's hospital",
            address: "123 Medical Center Dr",
            city: "Dallas",
            state: "TX",
            zipCode: "75201",
            arrivalTime: Date().addingTimeInterval(3600 * 24),
            endTime: Date().addingTimeInterval(3600 * 27),
            costume: "TK-501",
            notes: "Bring extra trading cards",
            isConfirmed: true
        )
    }
    
    static var previewList: [Troop] {
        [
            Troop(
                eventName: "Comic Con Appearance",
                eventDescription: "Annual comic convention appearance",
                address: "500 Convention Center Blvd",
                city: "Dallas",
                state: "TX",
                zipCode: "75202",
                arrivalTime: Date().addingTimeInterval(3600 * 48),
                endTime: Date().addingTimeInterval(3600 * 56),
                costume: "TK-501",
                isConfirmed: true
            ),
            Troop(
                eventName: "Birthday Party",
                eventDescription: "Private birthday party for a Make-A-Wish child",
                address: "789 Oak Lane",
                city: "Plano",
                state: "TX",
                zipCode: "75024",
                arrivalTime: Date().addingTimeInterval(3600 * 72),
                endTime: Date().addingTimeInterval(3600 * 75),
                costume: "Vader",
                isConfirmed: false
            ),
            Troop(
                eventName: "Movie Premiere",
                eventDescription: "Star Wars movie premiere at local theater",
                address: "1000 Theater Way",
                city: "Frisco",
                state: "TX",
                zipCode: "75034",
                arrivalTime: Date().addingTimeInterval(3600 * 168),
                endTime: Date().addingTimeInterval(3600 * 172),
                costume: "TK-501",
                notes: "Red carpet event",
                isConfirmed: true
            )
        ]
    }
}
