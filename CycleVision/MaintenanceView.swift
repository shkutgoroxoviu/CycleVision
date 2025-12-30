import SwiftUI

struct MaintenanceView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddMaintenance = false
    @State private var selectedFilter: MaintenanceFilter = .all
    
    enum MaintenanceFilter: String, CaseIterable {
        case all = "All"
        case recent = "Recent"
        case byType = "By Type"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Filter picker
                    filterPicker
                    
                    if dataManager.maintenanceRecords.isEmpty {
                        emptyState
                    } else {
                        maintenanceList
                    }
                }
            }
            .navigationTitle("Service Log")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        if !dataManager.bikes.isEmpty {
                            showingAddMaintenance = true
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(dataManager.bikes.isEmpty ? AppTheme.textSecondary : AppTheme.primaryOrange)
                    }
                    .disabled(dataManager.bikes.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddMaintenance) {
                AddMaintenanceView()
            }
        }
    }
    
    private var filterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(MaintenanceFilter.allCases, id: \.self) { filter in
                    FilterChip(title: filter.rawValue, isSelected: selectedFilter == filter)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedFilter = filter
                            }
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(AppTheme.primaryOrange.opacity(0.12))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "wrench.and.screwdriver")
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(AppTheme.primaryOrange)
            }
            
            VStack(spacing: 10) {
                Text("No Service Records")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(dataManager.bikes.isEmpty ? "Add a bike first to start\ntracking maintenance" : "Start logging maintenance\nto keep your bikes in top shape")
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            if !dataManager.bikes.isEmpty {
                Button(action: { showingAddMaintenance = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("Log First Service")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .frame(maxWidth: 260)
            }
            
            Spacer()
            Spacer()
        }
        .padding(40)
    }
    
    private var maintenanceList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                switch selectedFilter {
                case .all:
                    ForEach(sortedRecords) { record in
                        MaintenanceCard(record: record, bikeName: dataManager.getBike(by: record.bikeId)?.name)
                            .contextMenu {
                                Button(role: .destructive) {
                                    withAnimation {
                                        dataManager.deleteMaintenanceRecord(record)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                    
                case .recent:
                    ForEach(recentRecords) { record in
                        MaintenanceCard(record: record, bikeName: dataManager.getBike(by: record.bikeId)?.name)
                            .contextMenu {
                                Button(role: .destructive) {
                                    withAnimation {
                                        dataManager.deleteMaintenanceRecord(record)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                    
                case .byType:
                    ForEach(MaintenanceType.allCases, id: \.self) { type in
                        let records = recordsByType(type)
                        if !records.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: type.icon)
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(AppTheme.primaryOrange)
                                    
                                    Text(type.rawValue)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(AppTheme.textPrimary)
                                    
                                    Spacer()
                                    
                                    Text("\(records.count)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(AppTheme.primaryOrange)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(AppTheme.primaryOrange.opacity(0.12))
                                        .cornerRadius(8)
                                }
                                
                                ForEach(records) { record in
                                    MaintenanceCard(record: record, bikeName: dataManager.getBike(by: record.bikeId)?.name, compact: true)
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                withAnimation {
                                                    dataManager.deleteMaintenanceRecord(record)
                                                }
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                            .padding(.bottom, 8)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
    
    private var sortedRecords: [MaintenanceRecord] {
        dataManager.maintenanceRecords.sorted { $0.date > $1.date }
    }
    
    private var recentRecords: [MaintenanceRecord] {
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        return sortedRecords.filter { $0.date >= thirtyDaysAgo }
    }
    
    private func recordsByType(_ type: MaintenanceType) -> [MaintenanceRecord] {
        sortedRecords.filter { $0.type == type }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        Text(title)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(isSelected ? AppTheme.primaryGradient : LinearGradient(colors: [AppTheme.cardBackground], startPoint: .top, endPoint: .bottom))
            .cornerRadius(20)
            .shadow(color: isSelected ? AppTheme.primaryOrange.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
    }
}

struct MaintenanceCard: View {
    let record: MaintenanceRecord
    let bikeName: String?
    var compact: Bool = false
    
    var body: some View {
        HStack(spacing: 14) {
            if !compact {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppTheme.primaryOrange.opacity(0.12))
                        .frame(width: 52, height: 52)
                    
                    Image(systemName: record.type.icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(AppTheme.primaryOrange)
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                if !compact {
                    Text(record.type.rawValue)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }
                
                Text(bikeName ?? "Unknown Bike")
                    .font(.system(size: compact ? 15 : 14))
                    .foregroundColor(compact ? AppTheme.textPrimary : AppTheme.textSecondary)
                
                if !record.notes.isEmpty && !compact {
                    Text(record.notes)
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                Text(record.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
                
                if let cost = record.cost, cost > 0 {
                    Text("$\(Int(cost))")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.goldenYellow)
                }
            }
        }
        .padding(compact ? 14 : 16)
        .cardStyle()
    }
}

#Preview {
    MaintenanceView()
        .environmentObject(DataManager.shared)
}

