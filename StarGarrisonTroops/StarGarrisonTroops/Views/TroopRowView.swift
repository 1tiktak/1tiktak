import SwiftUI

struct TroopRowView: View {
    let troop: Troop
    
    var body: some View {
        HStack(spacing: 12) {
            statusIndicator
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(troop.eventName)
                        .font(.headline)
                        .lineLimit(1)
                    
                    if troop.isConfirmed {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                    }
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                    Text(troop.arrivalTime.formatted(date: .abbreviated, time: .omitted))
                        .font(.subheadline)
                }
                .foregroundStyle(.secondary)
                
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption2)
                    Text("\(troop.arrivalTime.formatted(date: .omitted, time: .shortened)) - \(troop.endTime.formatted(date: .omitted, time: .shortened))")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
                
                if !troop.city.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.caption2)
                        Text(troop.city + (troop.state.isEmpty ? "" : ", \(troop.state)"))
                            .font(.caption)
                            .lineLimit(1)
                    }
                    .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(relativeDateString)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(relativeColor)
                
                if !troop.costume.isEmpty {
                    Text(troop.costume)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.15))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private var statusIndicator: some View {
        Circle()
            .fill(statusColor)
            .frame(width: 12, height: 12)
    }
    
    private var statusColor: Color {
        if troop.isActive {
            return .green
        } else if troop.isUpcoming {
            return .blue
        } else {
            return .gray
        }
    }
    
    private var relativeDateString: String {
        if troop.isActive {
            return "NOW"
        } else if troop.isPast {
            return "Past"
        } else {
            let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
            if days == 0 {
                return "Today"
            } else if days == 1 {
                return "Tomorrow"
            } else if days < 7 {
                return "In \(days) days"
            } else {
                let weeks = days / 7
                return weeks == 1 ? "In 1 week" : "In \(weeks) weeks"
            }
        }
    }
    
    private var relativeColor: Color {
        if troop.isActive {
            return .green
        } else if troop.isPast {
            return .gray
        } else {
            let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
            if days <= 3 {
                return .orange
            } else {
                return .blue
            }
        }
    }
}

#Preview {
    List {
        TroopRowView(troop: .preview)
    }
}
