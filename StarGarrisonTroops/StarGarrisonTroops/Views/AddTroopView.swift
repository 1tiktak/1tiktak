import SwiftUI

struct AddTroopView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var eventName = ""
    @State private var eventDescription = ""
    @State private var address = ""
    @State private var city = ""
    @State private var state = ""
    @State private var zipCode = ""
    @State private var arrivalTime = Date()
    @State private var endTime = Date().addingTimeInterval(3600 * 3)
    @State private var costume = ""
    @State private var notes = ""
    @State private var isConfirmed = false
    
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
            .navigationTitle("Add Troop")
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
        } footer: {
            Text("Enter the name and details of the troop event.")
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
        } footer: {
            Text("Add your costume ID and any notes for this troop.")
        }
    }
    
    private func saveTroop() {
        let troop = Troop(
            eventName: eventName.trimmingCharacters(in: .whitespaces),
            eventDescription: eventDescription.trimmingCharacters(in: .whitespaces),
            address: address.trimmingCharacters(in: .whitespaces),
            city: city.trimmingCharacters(in: .whitespaces),
            state: state.trimmingCharacters(in: .whitespaces),
            zipCode: zipCode.trimmingCharacters(in: .whitespaces),
            arrivalTime: arrivalTime,
            endTime: endTime,
            costume: costume.trimmingCharacters(in: .whitespaces),
            notes: notes.trimmingCharacters(in: .whitespaces),
            isConfirmed: isConfirmed
        )
        
        modelContext.insert(troop)
        dismiss()
    }
}

#Preview {
    AddTroopView()
        .modelContainer(for: Troop.self, inMemory: true)
}
