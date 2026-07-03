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
        case upcoming = "Upcoming"
        case past = "Past"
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
            VStack(spacing: 0) {
                filterPicker
                
                if filteredTroops.isEmpty {
                    emptyStateView
                } else {
                    troopList
                }
            }
            .navigationTitle("Star Garrison")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTroop = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddTroop) {
                AddTroopView()
            }
            .searchable(text: $searchText, prompt: "Search troops...")
        }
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
            
            Image(systemName: "person.3.fill")
                .font(.system(size: 80))
                .foregroundStyle(.secondary)
            
            Text("No Troops Found")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Add your first troop to get started tracking your 501st appearances!")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: { showingAddTroop = true }) {
                Label("Add Troop", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.top)
            
            Spacer()
        }
    }
    
    private var troopList: some View {
        List {
            ForEach(filteredTroops) { troop in
                NavigationLink(destination: TroopDetailView(troop: troop)) {
                    TroopRowView(troop: troop)
                }
            }
            .onDelete(perform: deleteTroops)
        }
        .listStyle(.insetGrouped)
    }
    
    private func deleteTroops(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(filteredTroops[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Troop.self, inMemory: true)
}
