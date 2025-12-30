import SwiftUI

struct ChecklistView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingNewChecklist = false
    @State private var selectedCategory: ChecklistCategory = .preRide
    @State private var newChecklistName = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Quick create section
                    quickCreateSection
                    
                    if dataManager.checklists.isEmpty {
                        emptyState
                    } else {
                        checklistsList
                    }
                }
            }
            .navigationTitle("Checklists")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingNewChecklist) {
                NewChecklistSheet(
                    selectedCategory: $selectedCategory,
                    checklistName: $newChecklistName,
                    onSave: createChecklist
                )
            }
        }
    }
    
    private var quickCreateSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Create")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(ChecklistCategory.allCases.filter { $0 != .custom }, id: \.self) { category in
                        QuickCreateButton(category: category)
                            .onTapGesture {
                                createDefaultChecklist(category: category)
                            }
                    }
                    
                    // Custom checklist button
                    Button(action: { showingNewChecklist = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 18))
                            Text("Custom")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(AppTheme.primaryOrange)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(AppTheme.primaryOrange.opacity(0.12))
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(AppTheme.cardBackground)
    }
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(AppTheme.primaryOrange.opacity(0.12))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checklist")
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(AppTheme.primaryOrange)
            }
            
            VStack(spacing: 10) {
                Text("No Checklists")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text("Create pre-ride, maintenance or\ntouring checklists to stay organized")
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            Spacer()
        }
        .padding(40)
    }
    
    private var checklistsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(dataManager.checklists) { checklist in
                    ChecklistCard(checklist: checklist)
                        .contextMenu {
                            Button(role: .destructive) {
                                withAnimation {
                                    dataManager.deleteChecklist(checklist)
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    private func createDefaultChecklist(category: ChecklistCategory) {
        let checklist = dataManager.createDefaultChecklist(category: category)
        withAnimation {
            dataManager.addChecklist(checklist)
        }
    }
    
    private func createChecklist() {
        let name = newChecklistName.isEmpty ? "\(selectedCategory.rawValue) Checklist" : newChecklistName
        let items = selectedCategory == .custom ? [] : selectedCategory.defaultItems.map { ChecklistItem(title: $0, isCompleted: false) }
        
        let checklist = Checklist(
            name: name,
            category: selectedCategory,
            items: items,
            createdDate: Date()
        )
        
        withAnimation {
            dataManager.addChecklist(checklist)
        }
        
        newChecklistName = ""
        showingNewChecklist = false
    }
}

struct QuickCreateButton: View {
    let category: ChecklistCategory
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: category.icon)
                .font(.system(size: 16, weight: .medium))
            Text(category.rawValue)
                .font(.system(size: 14, weight: .medium))
        }
        .foregroundColor(AppTheme.textPrimary)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppTheme.backgroundPrimary)
        .cornerRadius(12)
    }
}

struct ChecklistCard: View {
    @EnvironmentObject var dataManager: DataManager
    let checklist: Checklist
    @State private var isExpanded = false
    @State private var showingAddItem = false
    @State private var newItemText = ""
    
    var completedCount: Int {
        checklist.items.filter { $0.isCompleted }.count
    }
    
    var progress: Double {
        guard !checklist.items.isEmpty else { return 0 }
        return Double(completedCount) / Double(checklist.items.count)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .stroke(AppTheme.primaryOrange.opacity(0.3), lineWidth: 4)
                            .frame(width: 48, height: 48)
                        
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(AppTheme.primaryOrange, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .frame(width: 48, height: 48)
                            .rotationEffect(.degrees(-90))
                        
                        Image(systemName: checklist.category.icon)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(AppTheme.primaryOrange)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(checklist.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                        
                        Text("\(completedCount)/\(checklist.items.count) completed")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(16)
            }
            .buttonStyle(.plain)
            
            // Expanded content
            if isExpanded {
                Divider()
                    .padding(.horizontal, 16)
                
                VStack(spacing: 0) {
                    ForEach(checklist.items) { item in
                        ChecklistItemRow(
                            item: item,
                            onToggle: {
                                dataManager.toggleChecklistItem(checklistId: checklist.id, itemId: item.id)
                            }
                        )
                        
                        if item.id != checklist.items.last?.id {
                            Divider()
                                .padding(.leading, 52)
                        }
                    }
                    
                    // Add item section
                    if showingAddItem {
                        Divider()
                        HStack(spacing: 12) {
                            TextField("New item", text: $newItemText)
                                .font(.system(size: 15))
                                .padding(12)
                                .background(AppTheme.backgroundPrimary)
                                .cornerRadius(8)
                            
                            Button(action: addItem) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(AppTheme.primaryOrange)
                            }
                            .disabled(newItemText.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                        .padding(16)
                    } else {
                        Divider()
                        Button(action: { showingAddItem = true }) {
                            HStack(spacing: 8) {
                                Image(systemName: "plus")
                                    .font(.system(size: 14, weight: .medium))
                                Text("Add Item")
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .foregroundColor(AppTheme.primaryOrange)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                        }
                    }
                }
            }
        }
        .cardStyle()
    }
    
    private func addItem() {
        guard !newItemText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        var updatedChecklist = checklist
        updatedChecklist.items.append(ChecklistItem(title: newItemText.trimmingCharacters(in: .whitespaces), isCompleted: false))
        dataManager.updateChecklist(updatedChecklist)
        
        newItemText = ""
        showingAddItem = false
    }
}

struct ChecklistItemRow: View {
    let item: ChecklistItem
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(item.isCompleted ? AppTheme.accentGreen : AppTheme.textSecondary.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if item.isCompleted {
                        Circle()
                            .fill(AppTheme.accentGreen)
                            .frame(width: 24, height: 24)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                Text(item.title)
                    .font(.system(size: 15))
                    .foregroundColor(item.isCompleted ? AppTheme.textSecondary : AppTheme.textPrimary)
                    .strikethrough(item.isCompleted, color: AppTheme.textSecondary)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}

struct NewChecklistSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCategory: ChecklistCategory
    @Binding var checklistName: String
    var onSave: () -> Void
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    FormSection(title: "Checklist Name") {
                        TextField("Enter name (optional)", text: $checklistName)
                            .padding(14)
                            .background(AppTheme.backgroundPrimary)
                            .cornerRadius(10)
                    }
                    
                    FormSection(title: "Category") {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(ChecklistCategory.allCases, id: \.self) { category in
                                CategoryCard(
                                    category: category,
                                    isSelected: selectedCategory == category
                                )
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: onSave) {
                        Text("Create Checklist")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                .padding(20)
            }
            .navigationTitle("New Checklist")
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
}

struct CategoryCard: View {
    let category: ChecklistCategory
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: category.icon)
                .font(.system(size: 26, weight: .medium))
                .foregroundColor(isSelected ? .white : AppTheme.primaryOrange)
            
            Text(category.rawValue)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(isSelected ? AppTheme.primaryGradient : LinearGradient(colors: [AppTheme.cardBackground], startPoint: .top, endPoint: .bottom))
        .cornerRadius(14)
        .shadow(color: isSelected ? AppTheme.primaryOrange.opacity(0.3) : AppTheme.deepOrange.opacity(0.05), radius: isSelected ? 12 : 6, x: 0, y: 4)
    }
}

#Preview {
    ChecklistView()
        .environmentObject(DataManager.shared)
}

