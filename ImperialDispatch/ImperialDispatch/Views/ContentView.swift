import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Troop.arrivalTime) private var troops: [Troop]
    @State private var showingAddTroop = false
    @State private var searchText = ""
    @State private var selectedFilter: TroopFilter = .upcoming
    
    enum TroopFilter: String, CaseIterable {
        case all = "All"
        case upcoming = "Active"
        case past = "Archive"
        case confirmed = "Confirmed"
    }
    
    var filteredTroops: [Troop] {
        var result = troops
        
        switch selectedFilter {
        case .all:
            break
        case .upcoming:
            result = result.filter { $0.isUpcoming || $0.isActive }
        case .past:
            result = result.filter { $0.isPast }
        case .confirmed:
            result = result.filter { $0.isConfirmed }
        }
        
        if !searchText.isEmpty {
            result = result.filter {
                $0.eventName.localizedCaseInsensitiveContains(searchText) ||
                $0.eventDescription.localizedCaseInsensitiveContains(searchText) ||
                $0.address.localizedCaseInsensitiveContains(searchText) ||
                $0.city.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ImperialTheme.backgroundGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    headerBanner
                    filterPicker
                    
                    if filteredTroops.isEmpty {
                        emptyStateView
                    } else {
                        troopList
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image(systemName: "shield.lefthalf.filled")
                            .foregroundColor(ImperialTheme.crimson)
                        Text("IMPERIAL DISPATCH")
                            .font(.system(.headline, design: .monospaced, weight: .black))
                            .tracking(3)
                            .foregroundColor(ImperialTheme.textPrimary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTroop = true }) {
                        Image(systemName: "plus.square.fill")
                            .font(.title2)
                            .foregroundColor(ImperialTheme.crimson)
                    }
                }
            }
            .toolbarBackground(ImperialTheme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showingAddTroop) {
                AddTroopView()
            }
            .searchable(text: $searchText, prompt: "Search deployments...")
        }
    }
    
    private var headerBanner: some View {
        VStack(spacing: 4) {
            Text("STAR GARRISON // 501ST LEGION")
                .font(.system(size: 10, design: .monospaced, weight: .bold))
                .tracking(3)
                .foregroundColor(ImperialTheme.textSecondary)
            
            Rectangle()
                .fill(ImperialTheme.crimson)
                .frame(height: 2)
                .padding(.horizontal, 60)
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
    
    private var filterPicker: some View {
        Picker("Filter", selection: $selectedFilter) {
            ForEach(TroopFilter.allCases, id: \.self) { filter in
                Text(filter.rawValue).tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .padding()
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 70))
                .foregroundColor(ImperialTheme.crimson.opacity(0.6))
            
            Text("NO DEPLOYMENTS LOGGED")
                .font(.system(.title3, design: .monospaced, weight: .bold))
                .tracking(2)
                .foregroundColor(ImperialTheme.textPrimary)
            
            Text("The Emperor awaits your first assignment.\nLog a deployment to begin.")
                .font(.subheadline)
                .foregroundColor(ImperialTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: { showingAddTroop = true }) {
                Label("LOG DEPLOYMENT", systemImage: "plus.square.fill")
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
                    .tracking(1)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(ImperialTheme.crimsonGradient)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding(.top)
            
            Spacer()
        }
    }
    
    private var troopList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredTroops) { troop in
                    NavigationLink(destination: TroopDetailView(troop: troop)) {
                        TroopRowView(troop: troop)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            withAnimation {
                                modelContext.delete(troop)
                            }
                        } label: {
                            Label("Delete Deployment", systemImage: "trash")
                        }
                    }
                }
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Troop.self, inMemory: true)
        .preferredColorScheme(.dark)
}
