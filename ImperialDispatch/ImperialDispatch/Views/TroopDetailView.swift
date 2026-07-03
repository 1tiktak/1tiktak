import SwiftUI

struct TroopDetailView: View {
    @Bindable var troop: Troop
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ZStack {
            ImperialTheme.backgroundGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 16) {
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
        }
        .navigationTitle("DEPLOYMENT BRIEF")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(ImperialTheme.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("EDIT") {
                    showingEditSheet = true
                }
                .font(.system(.subheadline, design: .monospaced, weight: .bold))
                .foregroundColor(ImperialTheme.crimson)
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditTroopView(troop: troop)
        }
        .alert("Delete Deployment", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                modelContext.delete(troop)
                dismiss()
            }
        } message: {
            Text("This deployment record will be permanently erased from Imperial archives.")
        }
    }
    
    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("OPERATION")
                    .imperialHeader()
                Spacer()
                statusBadge
            }
            
            Text(troop.eventName)
                .font(.system(.title2, design: .monospaced, weight: .black))
                .foregroundColor(ImperialTheme.textPrimary)
            
            if !troop.eventDescription.isEmpty {
                Text(troop.eventDescription)
                    .font(.subheadline)
                    .foregroundColor(ImperialTheme.textSecondary)
            }
            
            if troop.isConfirmed {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                    Text("ATTENDANCE CONFIRMED")
                        .font(.system(.caption, design: .monospaced, weight: .bold))
                        .tracking(1)
                }
                .foregroundColor(ImperialTheme.holoGreen)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imperialPanel()
    }
    
    private var statusBadge: some View {
        Text(statusText)
            .font(.system(.caption2, design: .monospaced, weight: .bold))
            .tracking(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(statusColor.opacity(0.15))
            .foregroundColor(statusColor)
            .overlay(
                Capsule().stroke(statusColor.opacity(0.5), lineWidth: 1)
            )
            .clipShape(Capsule())
    }
    
    private var statusText: String {
        if troop.isActive {
            return "IN PROGRESS"
        } else if troop.isPast {
            return "COMPLETE"
        } else {
            return "PENDING"
        }
    }
    
    private var statusColor: Color {
        if troop.isActive {
            return ImperialTheme.holoGreen
        } else if troop.isPast {
            return ImperialTheme.textSecondary
        } else {
            return ImperialTheme.alertRed
        }
    }
    
    private var dateTimeCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("MISSION WINDOW")
                .imperialHeader()
            
            HStack {
                Image(systemName: "calendar")
                    .font(.title3)
                    .foregroundColor(ImperialTheme.crimson)
                    .frame(width: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("DATE")
                        .font(.system(size: 9, design: .monospaced, weight: .bold))
                        .foregroundColor(ImperialTheme.textSecondary)
                    Text(troop.arrivalTime.formatted(date: .complete, time: .omitted))
                        .font(.system(.subheadline, design: .monospaced, weight: .semibold))
                        .foregroundColor(ImperialTheme.textPrimary)
                }
                
                Spacer()
            }
            
            Divider().background(ImperialTheme.border)
            
            HStack {
                Image(systemName: "clock")
                    .font(.title3)
                    .foregroundColor(ImperialTheme.gold)
                    .frame(width: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("ARRIVAL — END")
                        .font(.system(size: 9, design: .monospaced, weight: .bold))
                        .foregroundColor(ImperialTheme.textSecondary)
                    Text("\(troop.arrivalTime.formatted(date: .omitted, time: .shortened)) — \(troop.endTime.formatted(date: .omitted, time: .shortened))")
                        .font(.system(.subheadline, design: .monospaced, weight: .semibold))
                        .foregroundColor(ImperialTheme.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("DURATION")
                        .font(.system(size: 9, design: .monospaced, weight: .bold))
                        .foregroundColor(ImperialTheme.textSecondary)
                    Text(troop.durationFormatted)
                        .font(.system(.subheadline, design: .monospaced, weight: .bold))
                        .foregroundColor(ImperialTheme.gold)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imperialPanel()
    }
    
    private var locationCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("COORDINATES")
                .imperialHeader()
            
            HStack {
                Image(systemName: "scope")
                    .font(.title3)
                    .foregroundColor(ImperialTheme.alertRed)
                    .frame(width: 32)
                
                if !troop.fullAddress.isEmpty {
                    Text(troop.fullAddress)
                        .font(.system(.subheadline, design: .monospaced, weight: .semibold))
                        .foregroundColor(ImperialTheme.textPrimary)
                } else {
                    Text("No coordinates specified")
                        .font(.system(.subheadline, design: .monospaced))
                        .foregroundColor(ImperialTheme.textSecondary)
                }
                
                Spacer()
            }
            
            if !troop.fullAddress.isEmpty {
                Button(action: openInMaps) {
                    HStack {
                        Image(systemName: "map.fill")
                        Text("NAVIGATE TO TARGET")
                            .tracking(1)
                    }
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(ImperialTheme.crimson.opacity(0.15))
                    .foregroundColor(ImperialTheme.alertRed)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(ImperialTheme.crimson.opacity(0.5), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imperialPanel()
    }
    
    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("LOADOUT & INTEL")
                .imperialHeader()
            
            if !troop.costume.isEmpty {
                HStack {
                    Image(systemName: "person.fill.viewfinder")
                        .font(.title3)
                        .foregroundColor(ImperialTheme.steel)
                        .frame(width: 32)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ARMOR / COSTUME")
                            .font(.system(size: 9, design: .monospaced, weight: .bold))
                            .foregroundColor(ImperialTheme.textSecondary)
                        Text(troop.costume.uppercased())
                            .font(.system(.subheadline, design: .monospaced, weight: .bold))
                            .foregroundColor(ImperialTheme.textPrimary)
                    }
                    
                    Spacer()
                }
            }
            
            if !troop.costume.isEmpty && !troop.notes.isEmpty {
                Divider().background(ImperialTheme.border)
            }
            
            if !troop.notes.isEmpty {
                HStack(alignment: .top) {
                    Image(systemName: "doc.text.fill")
                        .font(.title3)
                        .foregroundColor(ImperialTheme.gold)
                        .frame(width: 32)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("FIELD NOTES")
                            .font(.system(size: 9, design: .monospaced, weight: .bold))
                            .foregroundColor(ImperialTheme.textSecondary)
                        Text(troop.notes)
                            .font(.subheadline)
                            .foregroundColor(ImperialTheme.textPrimary)
                    }
                    
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imperialPanel()
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: { troop.isConfirmed.toggle() }) {
                HStack {
                    Image(systemName: troop.isConfirmed ? "xmark.seal" : "checkmark.seal.fill")
                    Text(troop.isConfirmed ? "REVOKE CONFIRMATION" : "CONFIRM ATTENDANCE")
                        .tracking(1)
                }
                .font(.system(.subheadline, design: .monospaced, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding()
                .background(troop.isConfirmed ? ImperialTheme.panel : ImperialTheme.holoGreen.opacity(0.15))
                .foregroundColor(troop.isConfirmed ? ImperialTheme.textSecondary : ImperialTheme.holoGreen)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(troop.isConfirmed ? ImperialTheme.border : ImperialTheme.holoGreen.opacity(0.5), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            
            Button(action: { showingDeleteAlert = true }) {
                HStack {
                    Image(systemName: "trash")
                    Text("ERASE FROM ARCHIVES")
                        .tracking(1)
                }
                .font(.system(.subheadline, design: .monospaced, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding()
                .background(ImperialTheme.crimson.opacity(0.15))
                .foregroundColor(ImperialTheme.alertRed)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(ImperialTheme.crimson.opacity(0.5), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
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
    .preferredColorScheme(.dark)
}
