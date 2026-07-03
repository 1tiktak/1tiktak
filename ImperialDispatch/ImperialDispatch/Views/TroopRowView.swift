import SwiftUI

struct TroopRowView: View {
    let troop: Troop
    
    var body: some View {
        HStack(spacing: 0) {
            // Left status stripe
            Rectangle()
                .fill(statusColor)
                .frame(width: 4)
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(troop.eventName)
                            .font(.system(.subheadline, design: .monospaced, weight: .bold))
                            .foregroundColor(ImperialTheme.textPrimary)
                            .lineLimit(1)
                        
                        if troop.isConfirmed {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(ImperialTheme.holoGreen)
                                .font(.caption)
                        }
                    }
                    
                    HStack(spacing: 10) {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 9))
                            Text(troop.arrivalTime.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(.caption, design: .monospaced))
                        }
                        
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 9))
                            Text(troop.arrivalTime.formatted(date: .omitted, time: .shortened))
                                .font(.system(.caption, design: .monospaced))
                        }
                    }
                    .foregroundColor(ImperialTheme.textSecondary)
                    
                    if !troop.city.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 9))
                            Text(troop.city + (troop.state.isEmpty ? "" : ", \(troop.state)"))
                                .font(.system(.caption, design: .monospaced))
                                .lineLimit(1)
                        }
                        .foregroundColor(ImperialTheme.steel)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 6) {
                    Text(relativeDateString)
                        .font(.system(.caption, design: .monospaced, weight: .bold))
                        .tracking(1)
                        .foregroundColor(relativeColor)
                    
                    if !troop.costume.isEmpty {
                        Text(troop.costume.uppercased())
                            .font(.system(size: 9, design: .monospaced, weight: .bold))
                            .tracking(1)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(ImperialTheme.crimson.opacity(0.2))
                            .foregroundColor(ImperialTheme.alertRed)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(ImperialTheme.crimson.opacity(0.5), lineWidth: 1)
                            )
                            .cornerRadius(4)
                    }
                    
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundColor(ImperialTheme.textSecondary)
                }
            }
            .padding(12)
        }
        .background(ImperialTheme.panelGradient)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(ImperialTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private var statusColor: Color {
        if troop.isActive {
            return ImperialTheme.holoGreen
        } else if troop.isUpcoming {
            return ImperialTheme.crimson
        } else {
            return ImperialTheme.textSecondary.opacity(0.4)
        }
    }
    
    private var relativeDateString: String {
        if troop.isActive {
            return "ACTIVE"
        } else if troop.isPast {
            return "COMPLETE"
        } else {
            let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
            if days == 0 {
                return "TODAY"
            } else if days == 1 {
                return "T-1 DAY"
            } else {
                return "T-\(days) DAYS"
            }
        }
    }
    
    private var relativeColor: Color {
        if troop.isActive {
            return ImperialTheme.holoGreen
        } else if troop.isPast {
            return ImperialTheme.textSecondary
        } else {
            let days = Calendar.current.dateComponents([.day], from: Date(), to: troop.arrivalTime).day ?? 0
            if days <= 3 {
                return ImperialTheme.gold
            } else {
                return ImperialTheme.alertRed
            }
        }
    }
}

#Preview {
    ZStack {
        ImperialTheme.background.ignoresSafeArea()
        TroopRowView(troop: .preview)
            .padding()
    }
    .preferredColorScheme(.dark)
}
