import SwiftUI

struct EditTroopView: View {
    @Bindable var troop: Troop
    @Environment(\.dismiss) private var dismiss
    
    @State private var eventName: String = ""
    @State private var eventDescription: String = ""
    @State private var address: String = ""
    @State private var city: String = ""
    @State private var state: String = ""
    @State private var zipCode: String = ""
    @State private var arrivalTime: Date = Date()
    @State private var endTime: Date = Date()
    @State private var costume: String = ""
    @State private var notes: String = ""
    @State private var isConfirmed: Bool = false
    
    var isValid: Bool {
        !eventName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                eventSection
                dateTimeSection
                locationSection
                detailsSection
            }
            .navigationTitle("Edit Troop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTroop()
                    }
                    .disabled(!isValid)
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                loadTroopData()
            }
        }
    }
    
    private var eventSection: some View {
        Section {
            TextField("Event Name", text: $eventName)
                .textContentType(.organizationName)
            
            TextField("Description (optional)", text: $eventDescription, axis: .vertical)
                .lineLimit(3...6)
            
            Toggle("Confirmed", isOn: $isConfirmed)
        } header: {
            Text("Event Info")
        }
    }
    
    private var dateTimeSection: some View {
        Section {
            DatePicker("Arrival Time", selection: $arrivalTime, displayedComponents: [.date, .hourAndMinute])
                .onChange(of: arrivalTime) { oldValue, newValue in
                    if endTime <= newValue {
                        endTime = newValue.addingTimeInterval(3600 * 3)
                    }
                }
            
            DatePicker("End Time", selection: $endTime, in: arrivalTime..., displayedComponents: [.date, .hourAndMinute])
        } header: {
            Text("Date & Time")
        } footer: {
            if endTime > arrivalTime {
                let duration = endTime.timeIntervalSince(arrivalTime)
                let hours = Int(duration) / 3600
                let minutes = (Int(duration) % 3600) / 60
                if hours > 0 && minutes > 0 {
                    Text("Duration: \(hours)h \(minutes)m")
                } else if hours > 0 {
                    Text("Duration: \(hours) hours")
                } else {
                    Text("Duration: \(minutes) minutes")
                }
            }
        }
    }
    
    private var locationSection: some View {
        Section {
            TextField("Street Address", text: $address)
                .textContentType(.streetAddressLine1)
            
            TextField("City", text: $city)
                .textContentType(.addressCity)
            
            HStack {
                TextField("State", text: $state)
                    .textContentType(.addressState)
                
                TextField("ZIP Code", text: $zipCode)
                    .textContentType(.postalCode)
                    .keyboardType(.numberPad)
            }
        } header: {
            Text("Location")
        }
    }
    
    private var detailsSection: some View {
        Section {
            TextField("Costume (e.g., TK-501, Vader)", text: $costume)
            
            TextField("Notes (optional)", text: $notes, axis: .vertical)
                .lineLimit(3...6)
        } header: {
            Text("Additional Details")
        }
    }
    
    private func loadTroopData() {
        eventName = troop.eventName
        eventDescription = troop.eventDescription
        address = troop.address
        city = troop.city
        state = troop.state
        zipCode = troop.zipCode
        arrivalTime = troop.arrivalTime
        endTime = troop.endTime
        costume = troop.costume
        notes = troop.notes
        isConfirmed = troop.isConfirmed
    }
    
    private func saveTroop() {
        troop.eventName = eventName.trimmingCharacters(in: .whitespaces)
        troop.eventDescription = eventDescription.trimmingCharacters(in: .whitespaces)
        troop.address = address.trimmingCharacters(in: .whitespaces)
        troop.city = city.trimmingCharacters(in: .whitespaces)
        troop.state = state.trimmingCharacters(in: .whitespaces)
        troop.zipCode = zipCode.trimmingCharacters(in: .whitespaces)
        troop.arrivalTime = arrivalTime
        troop.endTime = endTime
        troop.costume = costume.trimmingCharacters(in: .whitespaces)
        troop.notes = notes.trimmingCharacters(in: .whitespaces)
        troop.isConfirmed = isConfirmed
        
        dismiss()
    }
}

#Preview {
    EditTroopView(troop: .preview)
}
