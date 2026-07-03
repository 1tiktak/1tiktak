import SwiftUI
import MapKit

struct TroopDetailView: View {
    @Bindable var troop: Troop
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 32.7767, longitude: -96.7970),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard
                
                dateTimeCard
                
                locationCard
                
                if !troop.costume.isEmpty || !troop.notes.isEmpty {
                    detailsCard
                }
                
                actionButtons
            }
            .padding()
        }
        .navigationTitle("Troop Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showingEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditTroopView(troop: troop)
        }
        .alert("Delete Troop", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                modelContext.delete(troop)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this troop? This action cannot be undone.")
        }
    }
    
    private var headerCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(troop.eventName)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    if !troop.eventDescription.isEmpty {
                        Text(troop.eventDescription)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                statusBadge
            }
            
            if troop.isConfirmed {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.green)
                    Text("Confirmed")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    private var statusBadge: some View {
        Text(statusText)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(statusColor.opacity(0.15))
            .foregroundColor(statusColor)
            .cornerRadius(20)
    }
    
    private var statusText: String {
        if troop.isActive {
            return "In Progress"
        } else if troop.isPast {
            return "Completed"
        } else {
            return "Upcoming"
        }
    }
    
    private var statusColor: Color {
        if troop.isActive {
            return .green
        } else if troop.isPast {
            return .gray
        } else {
            return .blue
        }
    }
    
    private var dateTimeCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "calendar")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Date")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(troop.arrivalTime.formatted(date: .complete, time: .omitted))
                        .font(.headline)
                }
                
                Spacer()
            }
            
            Divider()
            
            HStack {
                Image(systemName: "clock")
                    .font(.title2)
                    .foregroundColor(.orange)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Time")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(troop.arrivalTime.formatted(date: .omitted, time: .shortened)) - \(troop.endTime.formatted(date: .omitted, time: .shortened))")
                        .font(.headline)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Duration")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(troop.durationFormatted)
                        .font(.headline)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    private var locationCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "mappin.circle.fill")
                    .font(.title2)
                    .foregroundColor(.red)
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Location")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if !troop.fullAddress.isEmpty {
                        Text(troop.fullAddress)
                            .font(.headline)
                    } else {
                        Text("No address specified")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
            }
            
            if !troop.fullAddress.isEmpty {
                Button(action: openInMaps) {
                    HStack {
                        Image(systemName: "map.fill")
                        Text("Open in Maps")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(10)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !troop.costume.isEmpty {
                HStack {
                    Image(systemName: "tshirt.fill")
                        .font(.title2)
                        .foregroundColor(.purple)
                        .frame(width: 40)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Costume")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(troop.costume)
                            .font(.headline)
                    }
                    
                    Spacer()
                }
            }
            
            if !troop.costume.isEmpty && !troop.notes.isEmpty {
                Divider()
            }
            
            if !troop.notes.isEmpty {
                HStack(alignment: .top) {
                    Image(systemName: "note.text")
                        .font(.title2)
                        .foregroundColor(.yellow)
                        .frame(width: 40)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Notes")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(troop.notes)
                            .font(.body)
                    }
                    
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: { troop.isConfirmed.toggle() }) {
                HStack {
                    Image(systemName: troop.isConfirmed ? "checkmark.seal.fill" : "checkmark.seal")
                    Text(troop.isConfirmed ? "Mark as Unconfirmed" : "Mark as Confirmed")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(troop.isConfirmed ? Color.gray.opacity(0.1) : Color.green.opacity(0.1))
                .foregroundColor(troop.isConfirmed ? .gray : .green)
                .cornerRadius(12)
            }
            
            Button(action: { showingDeleteAlert = true }) {
                HStack {
                    Image(systemName: "trash")
                    Text("Delete Troop")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.1))
                .foregroundColor(.red)
                .cornerRadius(12)
            }
        }
    }
    
    private func openInMaps() {
        let addressString = troop.fullAddress.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "http://maps.apple.com/?address=\(addressString)") {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    NavigationStack {
        TroopDetailView(troop: .preview)
    }
}
