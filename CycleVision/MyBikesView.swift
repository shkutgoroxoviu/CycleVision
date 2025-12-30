import SwiftUI

struct MyBikesView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddBike = false
    @State private var selectedBike: Bike?
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                if dataManager.bikes.isEmpty {
                    emptyState
                } else {
                    bikesList
                }
            }
            .navigationTitle("My Bikes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddBike = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(AppTheme.primaryOrange)
                    }
                }
            }
            .sheet(isPresented: $showingAddBike) {
                AddBikeView()
            }
            .sheet(item: $selectedBike) { bike in
                BikeDetailView(bike: bike)
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryOrange.opacity(0.12))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "bicycle")
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(AppTheme.primaryOrange)
            }
            
            VStack(spacing: 10) {
                Text("No Bikes Yet")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text("Add your first bike to start tracking\nmaintenance and mileage")
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: { showingAddBike = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Add Your First Bike")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .frame(maxWidth: 260)
        }
        .padding(40)
    }
    
    private var bikesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(dataManager.bikes) { bike in
                    BikeCard(bike: bike)
                        .onTapGesture {
                            selectedBike = bike
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

struct BikeCard: View {
    let bike: Bike
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                // Bike type icon
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(AppTheme.primaryGradient)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: bike.type.icon)
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(bike.name)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    
                    Text("\(bike.brand) \(bike.model)")
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.textSecondary)
                    
                    Text(bike.type.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppTheme.primaryOrange)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AppTheme.primaryOrange.opacity(0.12))
                        .cornerRadius(6)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.textSecondary.opacity(0.5))
            }
            
            // Stats row
            HStack(spacing: 0) {
                BikeStatItem(icon: "road.lanes", value: "\(Int(bike.totalDistance)) mi", label: "Distance")
                
                Divider()
                    .frame(height: 30)
                
                BikeStatItem(icon: "calendar", value: "\(bike.year)", label: "Year")
                
                Divider()
                    .frame(height: 30)
                
                BikeStatItem(icon: "wrench", value: "\(maintenanceCount)", label: "Services")
            }
            .padding(.top, 4)
        }
        .padding(18)
        .cardStyle()
    }
    
    private var maintenanceCount: Int {
        dataManager.getMaintenanceRecords(for: bike.id).count
    }
}

struct BikeStatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppTheme.primaryOrange)
                
                Text(value)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }
            
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    MyBikesView()
        .environmentObject(DataManager.shared)
}

