import SwiftUI

struct BikeDetailView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    let bike: Bike
    @State private var showingEditDistance = false
    @State private var newDistance: Double = 0
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header card
                        headerCard
                        
                        // Specifications
                        specificationsSection
                        
                        // Distance tracker
                        distanceSection
                        
                        // Maintenance history
                        maintenanceSection
                        
                        // Delete button
                        deleteButton
                    }
                    .padding(20)
                }
            }
            .navigationTitle(bike.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(AppTheme.primaryOrange)
                }
            }
            .alert("Update Distance", isPresented: $showingEditDistance) {
                TextField("Distance in miles", value: $newDistance, format: .number)
                    .keyboardType(.decimalPad)
                Button("Cancel", role: .cancel) { }
                Button("Update") {
                    updateDistance()
                }
            } message: {
                Text("Enter the new total distance for this bike")
            }
            .alert("Delete Bike", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    dataManager.deleteBike(bike)
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to delete this bike? All maintenance records will also be removed.")
            }
        }
    }
    
    private var headerCard: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 100, height: 100)
                
                Image(systemName: bike.type.icon)
                    .font(.system(size: 44, weight: .medium))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 8) {
                Text(bike.name)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text("\(bike.brand) \(bike.model)")
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.textSecondary)
                
                Text(bike.type.rawValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.primaryOrange)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(AppTheme.primaryOrange.opacity(0.12))
                    .cornerRadius(8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .cardStyle()
    }
    
    private var specificationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Specifications")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            VStack(spacing: 12) {
                SpecRow(icon: "calendar", label: "Year", value: "\(bike.year)")
                Divider()
                SpecRow(icon: "paintpalette", label: "Color", value: bike.color.isEmpty ? "Not specified" : bike.color)
                Divider()
                SpecRow(icon: "circle", label: "Wheel Size", value: bike.wheelSize)
                Divider()
                SpecRow(icon: "square.resize", label: "Frame Size", value: bike.frameSize)
                Divider()
                SpecRow(icon: "cart", label: "Purchased", value: bike.purchaseDate.formatted(date: .abbreviated, time: .omitted))
            }
            .padding(18)
            .cardStyle()
            
            if !bike.notes.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Notes")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                    
                    Text(bike.notes)
                        .font(.system(size: 15))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .cardStyle()
            }
        }
    }
    
    private var distanceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Distance Tracker")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Total Distance")
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.textSecondary)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(bike.totalDistance))")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(AppTheme.primaryOrange)
                        
                        Text("miles")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    newDistance = bike.totalDistance
                    showingEditDistance = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "pencil")
                        Text("Update")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
            }
            .padding(18)
            .cardStyle()
        }
    }
    
    private var maintenanceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Service History")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Spacer()
                
                Text("\(dataManager.getMaintenanceRecords(for: bike.id).count) records")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            let records = dataManager.getMaintenanceRecords(for: bike.id)
            
            if records.isEmpty {
                EmptyStateCard(
                    icon: "wrench",
                    title: "No Service Records",
                    message: "Go to Service tab to log maintenance"
                )
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(records.prefix(5).enumerated()), id: \.element.id) { index, record in
                        ServiceHistoryRow(record: record)
                        
                        if index < min(4, records.count - 1) {
                            Divider()
                                .padding(.leading, 58)
                        }
                    }
                }
                .padding(.vertical, 4)
                .cardStyle()
            }
        }
    }
    
    private var deleteButton: some View {
        Button(action: {
            showingDeleteAlert = true
        }) {
            HStack(spacing: 8) {
                Image(systemName: "trash")
                Text("Delete Bike")
            }
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(AppTheme.accentRed)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.accentRed.opacity(0.1))
            .cornerRadius(12)
        }
        .padding(.top, 16)
    }
    
    private func updateDistance() {
        var updatedBike = bike
        updatedBike.totalDistance = newDistance
        dataManager.updateBike(updatedBike)
    }
}

struct SpecRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(AppTheme.primaryOrange)
                .frame(width: 24)
            
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(AppTheme.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(AppTheme.textPrimary)
        }
    }
}

struct ServiceHistoryRow: View {
    let record: MaintenanceRecord
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryOrange.opacity(0.12))
                    .frame(width: 40, height: 40)
                
                Image(systemName: record.type.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AppTheme.primaryOrange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(record.type.rawValue)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(record.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            Spacer()
            
            if let cost = record.cost, cost > 0 {
                Text("$\(Int(cost))")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.goldenYellow)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

#Preview {
    BikeDetailView(bike: Bike(
        name: "My Road Bike",
        type: .road,
        brand: "Trek",
        model: "Domane SL5",
        year: 2023,
        color: "Red",
        wheelSize: "700c",
        frameSize: "Medium",
        purchaseDate: Date(),
        totalDistance: 1250,
        notes: "Great bike for long rides"
    ))
    .environmentObject(DataManager.shared)
}

