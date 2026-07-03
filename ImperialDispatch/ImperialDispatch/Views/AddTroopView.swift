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
            .scrollContentBackground(.hidden)
            .background(ImperialTheme.backgroundGradient)
            .navigationTitle("LOG DEPLOYMENT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ImperialTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("ABORT") {
                        dismiss()
                    }
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
                    .foregroundColor(ImperialTheme.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("TRANSMIT") {
                        saveTroop()
                    }
                    .disabled(!isValid)
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
                    .foregroundColor(isValid ? ImperialTheme.crimson : ImperialTheme.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var eventSection: some View {
        Section {
            TextField("Operation Name", text: $eventName)
                .textContentType(.organizationName)
            
            TextField("Mission Brief (optional)", text: $eventDescription, axis: .vertical)
                .lineLimit(3...6)
            
            Toggle("Attendance Confirmed", isOn: $isConfirmed)
                .tint(ImperialTheme.crimson)
        } header: {
            Text("OPERATION INFO").imperialHeader()
        } footer: {
            Text("Enter the name and details of the deployment.")
        }
        .listRowBackground(ImperialTheme.panel)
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
            Text("MISSION WINDOW").imperialHeader()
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
        .listRowBackground(ImperialTheme.panel)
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
            Text("TARGET COORDINATES").imperialHeader()
        }
        .listRowBackground(ImperialTheme.panel)
    }
    
    private var detailsSection: some View {
        Section {
            TextField("Armor / Costume (e.g., TK-501)", text: $costume)
            
            TextField("Field Notes (optional)", text: $notes, axis: .vertical)
                .lineLimit(3...6)
        } header: {
            Text("LOADOUT & INTEL").imperialHeader()
        } footer: {
            Text("Add your costume ID and any notes for this deployment.")
        }
        .listRowBackground(ImperialTheme.panel)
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
