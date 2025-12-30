import SwiftUI

struct AddBikeView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var brand = ""
    @State private var model = ""
    @State private var selectedType: BikeType = .hybrid
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var color = ""
    @State private var wheelSize = "700c"
    @State private var frameSize = "Medium"
    @State private var purchaseDate = Date()
    @State private var totalDistance: Double = 0
    @State private var notes = ""
    
    let wheelSizes = ["20\"", "24\"", "26\"", "27.5\"", "29\"", "700c"]
    let frameSizes = ["XS", "Small", "Medium", "Large", "XL", "XXL"]
    
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !brand.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Basic Info Section
                        FormSection(title: "Basic Information") {
                            FormTextField(title: "Bike Name", placeholder: "My Road Bike", text: $name)
                            FormTextField(title: "Brand", placeholder: "Trek, Giant, etc.", text: $brand)
                            FormTextField(title: "Model", placeholder: "Model name", text: $model)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Type")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(BikeType.allCases, id: \.self) { type in
                                            BikeTypeChip(type: type, isSelected: selectedType == type)
                                                .onTapGesture {
                                                    withAnimation(.easeInOut(duration: 0.2)) {
                                                        selectedType = type
                                                    }
                                                }
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Specifications Section
                        FormSection(title: "Specifications") {
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Year")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppTheme.textSecondary)
                                    
                                    Picker("Year", selection: $year) {
                                        ForEach((1990...Calendar.current.component(.year, from: Date())).reversed(), id: \.self) { yr in
                                            Text(String(yr)).tag(yr)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .tint(AppTheme.primaryOrange)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(AppTheme.cardBackground)
                                    .cornerRadius(10)
                                }
                                
                                FormTextField(title: "Color", placeholder: "Red, Blue, etc.", text: $color)
                            }
                            
                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Wheel Size")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppTheme.textSecondary)
                                    
                                    Picker("Wheel Size", selection: $wheelSize) {
                                        ForEach(wheelSizes, id: \.self) { size in
                                            Text(size).tag(size)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .tint(AppTheme.primaryOrange)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(AppTheme.cardBackground)
                                    .cornerRadius(10)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Frame Size")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppTheme.textSecondary)
                                    
                                    Picker("Frame Size", selection: $frameSize) {
                                        ForEach(frameSizes, id: \.self) { size in
                                            Text(size).tag(size)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                    .tint(AppTheme.primaryOrange)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(AppTheme.cardBackground)
                                    .cornerRadius(10)
                                }
                            }
                        }
                        
                        // Additional Info Section
                        FormSection(title: "Additional Info") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Purchase Date")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                DatePicker("", selection: $purchaseDate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .tint(AppTheme.primaryOrange)
                                    .labelsHidden()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(AppTheme.cardBackground)
                                    .cornerRadius(10)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Current Mileage")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                HStack {
                                    TextField("0", value: $totalDistance, format: .number)
                                        .keyboardType(.decimalPad)
                                        .padding(14)
                                        .background(AppTheme.cardBackground)
                                        .cornerRadius(10)
                                    
                                    Text("miles")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                TextField("Any additional notes...", text: $notes, axis: .vertical)
                                    .lineLimit(3...6)
                                    .padding(14)
                                    .background(AppTheme.cardBackground)
                                    .cornerRadius(10)
                            }
                        }
                        
                        // Save Button
                        Button(action: saveBike) {
                            Text("Add Bike")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(!isValid)
                        .opacity(isValid ? 1 : 0.6)
                        .padding(.top, 8)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Add Bike")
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
    
    private func saveBike() {
        let bike = Bike(
            name: name.trimmingCharacters(in: .whitespaces),
            type: selectedType,
            brand: brand.trimmingCharacters(in: .whitespaces),
            model: model.trimmingCharacters(in: .whitespaces),
            year: year,
            color: color.trimmingCharacters(in: .whitespaces),
            wheelSize: wheelSize,
            frameSize: frameSize,
            purchaseDate: purchaseDate,
            totalDistance: totalDistance,
            notes: notes.trimmingCharacters(in: .whitespaces)
        )
        
        dataManager.addBike(bike)
        dismiss()
    }
}

struct FormSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            VStack(spacing: 16) {
                content
            }
            .padding(18)
            .background(AppTheme.cardBackground)
            .cornerRadius(16)
            .shadow(color: AppTheme.deepOrange.opacity(0.05), radius: 8, x: 0, y: 4)
        }
    }
}

struct FormTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
            
            TextField(placeholder, text: $text)
                .padding(14)
                .background(AppTheme.backgroundPrimary)
                .cornerRadius(10)
        }
    }
}

struct BikeTypeChip: View {
    let type: BikeType
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: type.icon)
                .font(.system(size: 14, weight: .medium))
            
            Text(type.rawValue)
                .font(.system(size: 13, weight: .medium))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
        .background(isSelected ? AppTheme.primaryGradient : LinearGradient(colors: [AppTheme.backgroundPrimary], startPoint: .top, endPoint: .bottom))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isSelected ? Color.clear : AppTheme.textSecondary.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    AddBikeView()
        .environmentObject(DataManager.shared)
}

