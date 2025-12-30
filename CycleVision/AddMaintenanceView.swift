import SwiftUI

struct AddMaintenanceView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedBikeId: UUID?
    @State private var selectedType: MaintenanceType = .chainLubrication
    @State private var date = Date()
    @State private var notes = ""
    @State private var cost: Double?
    @State private var mileageAtService: Double?
    
    var isValid: Bool {
        selectedBikeId != nil
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Bike Selection
                        FormSection(title: "Select Bike") {
                            VStack(spacing: 12) {
                                ForEach(dataManager.bikes) { bike in
                                    BikeSelectionRow(
                                        bike: bike,
                                        isSelected: selectedBikeId == bike.id
                                    )
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedBikeId = bike.id
                                            if let currentMileage = dataManager.getBike(by: bike.id)?.totalDistance {
                                                mileageAtService = currentMileage
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Service Type
                        FormSection(title: "Service Type") {
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(MaintenanceType.allCases, id: \.self) { type in
                                    ServiceTypeCard(
                                        type: type,
                                        isSelected: selectedType == type
                                    )
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedType = type
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Date and Details
                        FormSection(title: "Details") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Service Date")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .tint(AppTheme.primaryOrange)
                                    .labelsHidden()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(AppTheme.backgroundPrimary)
                                    .cornerRadius(10)
                            }
                            
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Cost ($)")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppTheme.textSecondary)
                                    
                                    TextField("0", value: $cost, format: .number)
                                        .keyboardType(.decimalPad)
                                        .padding(14)
                                        .background(AppTheme.backgroundPrimary)
                                        .cornerRadius(10)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Mileage")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppTheme.textSecondary)
                                    
                                    TextField("Current miles", value: $mileageAtService, format: .number)
                                        .keyboardType(.decimalPad)
                                        .padding(14)
                                        .background(AppTheme.backgroundPrimary)
                                        .cornerRadius(10)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                TextField("Any details about the service...", text: $notes, axis: .vertical)
                                    .lineLimit(3...5)
                                    .padding(14)
                                    .background(AppTheme.backgroundPrimary)
                                    .cornerRadius(10)
                            }
                        }
                        
                        // Recommended interval info
                        if selectedType.recommendedInterval > 0 {
                            HStack(spacing: 12) {
                                Image(systemName: "info.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(AppTheme.goldenYellow)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Recommended Interval")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(AppTheme.textPrimary)
                                    
                                    Text("Every \(selectedType.recommendedInterval) miles")
                                        .font(.system(size: 14))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                
                                Spacer()
                            }
                            .padding(16)
                            .background(AppTheme.goldenYellow.opacity(0.12))
                            .cornerRadius(12)
                        }
                        
                        // Save Button
                        Button(action: saveRecord) {
                            Text("Log Service")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!isValid)
                        .opacity(isValid ? 1 : 0.6)
                        .padding(.top, 8)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Log Service")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(AppTheme.primaryOrange)
                }
            }
        }
    }
    
    private func saveRecord() {
        guard let bikeId = selectedBikeId else { return }
        
        let record = MaintenanceRecord(
            bikeId: bikeId,
            type: selectedType,
            date: date,
            notes: notes.trimmingCharacters(in: .whitespaces),
            cost: cost,
            mileageAtService: mileageAtService
        )
        
        dataManager.addMaintenanceRecord(record)
        dismiss()
    }
}

struct BikeSelectionRow: View {
    let bike: Bike
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? AppTheme.primaryGradient : LinearGradient(colors: [AppTheme.backgroundPrimary], startPoint: .top, endPoint: .bottom))
                    .frame(width: 44, height: 44)
                
                Image(systemName: bike.type.icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(isSelected ? .white : AppTheme.primaryOrange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(bike.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text("\(bike.brand) \(bike.model)")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(AppTheme.primaryOrange)
            }
        }
        .padding(12)
        .background(isSelected ? AppTheme.primaryOrange.opacity(0.08) : AppTheme.backgroundPrimary)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? AppTheme.primaryOrange : Color.clear, lineWidth: 2)
        )
    }
}

struct ServiceTypeCard: View {
    let type: MaintenanceType
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: type.icon)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(isSelected ? .white : AppTheme.primaryOrange)
            
            Text(type.rawValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 90)
        .background(isSelected ? AppTheme.primaryGradient : LinearGradient(colors: [AppTheme.backgroundPrimary], startPoint: .top, endPoint: .bottom))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.clear : AppTheme.textSecondary.opacity(0.15), lineWidth: 1)
        )
    }
}

#Preview {
    AddMaintenanceView()
        .environmentObject(DataManager.shared)
}

