import Foundation
import SwiftUI

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var bikes: [Bike] = []
    @Published var maintenanceRecords: [MaintenanceRecord] = []
    @Published var checklists: [Checklist] = []
    @Published var hasCompletedOnboarding: Bool = false
    
    private let bikesKey = "saved_bikes"
    private let maintenanceKey = "saved_maintenance"
    private let checklistsKey = "saved_checklists"
    private let onboardingKey = "has_completed_onboarding"
    
    init() {
        loadData()
    }
    
    // MARK: - Data Persistence
    
    func loadData() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
        
        if let bikesData = UserDefaults.standard.data(forKey: bikesKey),
           let decodedBikes = try? JSONDecoder().decode([Bike].self, from: bikesData) {
            bikes = decodedBikes
        }
        
        if let maintenanceData = UserDefaults.standard.data(forKey: maintenanceKey),
           let decodedMaintenance = try? JSONDecoder().decode([MaintenanceRecord].self, from: maintenanceData) {
            maintenanceRecords = decodedMaintenance
        }
        
        if let checklistsData = UserDefaults.standard.data(forKey: checklistsKey),
           let decodedChecklists = try? JSONDecoder().decode([Checklist].self, from: checklistsData) {
            checklists = decodedChecklists
        }
    }
    
    func saveData() {
        if let bikesData = try? JSONEncoder().encode(bikes) {
            UserDefaults.standard.set(bikesData, forKey: bikesKey)
        }
        
        if let maintenanceData = try? JSONEncoder().encode(maintenanceRecords) {
            UserDefaults.standard.set(maintenanceData, forKey: maintenanceKey)
        }
        
        if let checklistsData = try? JSONEncoder().encode(checklists) {
            UserDefaults.standard.set(checklistsData, forKey: checklistsKey)
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }
    
    // MARK: - Bike Operations
    
    func addBike(_ bike: Bike) {
        bikes.append(bike)
        saveData()
    }
    
    func updateBike(_ bike: Bike) {
        if let index = bikes.firstIndex(where: { $0.id == bike.id }) {
            bikes[index] = bike
            saveData()
        }
    }
    
    func deleteBike(_ bike: Bike) {
        bikes.removeAll { $0.id == bike.id }
        maintenanceRecords.removeAll { $0.bikeId == bike.id }
        saveData()
    }
    
    func getBike(by id: UUID) -> Bike? {
        bikes.first { $0.id == id }
    }
    
    // MARK: - Maintenance Operations
    
    func addMaintenanceRecord(_ record: MaintenanceRecord) {
        maintenanceRecords.append(record)
        saveData()
    }
    
    func deleteMaintenanceRecord(_ record: MaintenanceRecord) {
        maintenanceRecords.removeAll { $0.id == record.id }
        saveData()
    }
    
    func getMaintenanceRecords(for bikeId: UUID) -> [MaintenanceRecord] {
        maintenanceRecords
            .filter { $0.bikeId == bikeId }
            .sorted { $0.date > $1.date }
    }
    
    func getRecentMaintenance(limit: Int = 5) -> [MaintenanceRecord] {
        Array(maintenanceRecords.sorted { $0.date > $1.date }.prefix(limit))
    }
    
    // MARK: - Checklist Operations
    
    func addChecklist(_ checklist: Checklist) {
        checklists.append(checklist)
        saveData()
    }
    
    func updateChecklist(_ checklist: Checklist) {
        if let index = checklists.firstIndex(where: { $0.id == checklist.id }) {
            checklists[index] = checklist
            saveData()
        }
    }
    
    func deleteChecklist(_ checklist: Checklist) {
        checklists.removeAll { $0.id == checklist.id }
        saveData()
    }
    
    func toggleChecklistItem(checklistId: UUID, itemId: UUID) {
        if let checklistIndex = checklists.firstIndex(where: { $0.id == checklistId }),
           let itemIndex = checklists[checklistIndex].items.firstIndex(where: { $0.id == itemId }) {
            checklists[checklistIndex].items[itemIndex].isCompleted.toggle()
            saveData()
        }
    }
    
    func createDefaultChecklist(category: ChecklistCategory) -> Checklist {
        let items = category.defaultItems.map { ChecklistItem(title: $0, isCompleted: false) }
        return Checklist(
            name: "\(category.rawValue) Checklist",
            category: category,
            items: items,
            createdDate: Date()
        )
    }
    
    // MARK: - Statistics
    
    func getTotalBikes() -> Int {
        bikes.count
    }
    
    func getTotalMaintenanceRecords() -> Int {
        maintenanceRecords.count
    }
    
    func getTotalDistance() -> Double {
        bikes.reduce(0) { $0 + $1.totalDistance }
    }
    
    func getMaintenanceCosts() -> Double {
        maintenanceRecords.compactMap { $0.cost }.reduce(0, +)
    }
}

