import SwiftUI

struct HomeView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header section
                    headerSection
                    
                    // Quick stats
                    statsSection
                    
                    // Recent maintenance
                    recentMaintenanceSection
                    
                    // Quick actions
                    quickActionsSection
                    
                    // Tips section
                    tipsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .background(AppTheme.backgroundPrimary)
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greetingText)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
            
            Text("Ready to Ride?")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }
    
    // MARK: - Stats Section
    
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                StatCard(
                    icon: "bicycle",
                    value: "\(dataManager.getTotalBikes())",
                    label: "Bikes",
                    color: AppTheme.primaryOrange
                )
                
                StatCard(
                    icon: "wrench",
                    value: "\(dataManager.getTotalMaintenanceRecords())",
                    label: "Services",
                    color: AppTheme.goldenYellow
                )
            }
            
            HStack(spacing: 16) {
                StatCard(
                    icon: "road.lanes",
                    value: formatDistance(dataManager.getTotalDistance()),
                    label: "Total Distance",
                    color: AppTheme.brightOrange
                )
                
                StatCard(
                    icon: "checklist",
                    value: "\(dataManager.checklists.count)",
                    label: "Checklists",
                    color: AppTheme.primaryYellow
                )
            }
        }
    }
    
    private func formatDistance(_ distance: Double) -> String {
        if distance >= 1000 {
            return String(format: "%.1fk", distance / 1000)
        }
        return "\(Int(distance))"
    }
    
    // MARK: - Recent Maintenance Section
    
    private var recentMaintenanceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Service")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            if dataManager.getRecentMaintenance().isEmpty {
                EmptyStateCard(
                    icon: "wrench.and.screwdriver",
                    title: "No Service Records",
                    message: "Add your first maintenance record to track bike care"
                )
            } else {
                VStack(spacing: 12) {
                    ForEach(dataManager.getRecentMaintenance(limit: 3)) { record in
                        MaintenanceRowCard(record: record, bikeName: dataManager.getBike(by: record.bikeId)?.name)
                    }
                }
            }
        }
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    QuickActionButton(icon: "plus.circle.fill", title: "Add Bike", color: AppTheme.primaryOrange)
                    QuickActionButton(icon: "wrench.fill", title: "Log Service", color: AppTheme.goldenYellow)
                    QuickActionButton(icon: "checklist", title: "New List", color: AppTheme.brightOrange)
                    QuickActionButton(icon: "book.fill", title: "Read Guide", color: AppTheme.primaryYellow)
                }
            }
        }
    }
    
    // MARK: - Tips Section
    
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cycling Tip")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            TipCard(tip: randomTip)
        }
    }
    
    private var randomTip: CyclingTip {
        let tips = CyclingTip.allTips
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return tips[dayOfYear % tips.count]
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
}

struct EmptyStateCard: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 36, weight: .light))
                .foregroundColor(AppTheme.primaryOrange.opacity(0.6))
            
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)
            
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 20)
        .cardStyle()
    }
}

struct MaintenanceRowCard: View {
    let record: MaintenanceRecord
    let bikeName: String?
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryOrange.opacity(0.12))
                    .frame(width: 44, height: 44)
                
                Image(systemName: record.type.icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(AppTheme.primaryOrange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(record.type.rawValue)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(bikeName ?? "Unknown Bike")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
            
            Spacer()
            
            Text(record.date.formatted(date: .abbreviated, time: .omitted))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
        }
        .padding(14)
        .cardStyle()
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(width: 80)
    }
}

struct TipCard: View {
    let tip: CyclingTip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: tip.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppTheme.primaryOrange)
                
                Text(tip.category)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.primaryOrange)
                
                Spacer()
            }
            
            Text(tip.title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            Text(tip.content)
                .font(.system(size: 15))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [AppTheme.lightYellow.opacity(0.4), AppTheme.cardBackground],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: AppTheme.deepOrange.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

struct CyclingTip: Identifiable {
    let id = UUID()
    let icon: String
    let category: String
    let title: String
    let content: String
    
    static let allTips: [CyclingTip] = [
        CyclingTip(icon: "drop", category: "Maintenance", title: "Chain Lubrication", content: "Apply chain lube every 100-200 miles or after wet rides. Wipe off excess to prevent dirt buildup."),
        CyclingTip(icon: "gauge", category: "Safety", title: "Tire Pressure", content: "Check tire pressure before every ride. Proper inflation prevents flats and improves efficiency."),
        CyclingTip(icon: "hand.raised", category: "Maintenance", title: "Brake Check", content: "Test your brakes before each ride. Replace pads when the wear indicator shows."),
        CyclingTip(icon: "eye", category: "Safety", title: "Be Visible", content: "Use front and rear lights even during the day. Bright clothing helps drivers see you."),
        CyclingTip(icon: "figure.walk", category: "Road Rules", title: "Pedestrian Priority", content: "Always yield to pedestrians on shared paths. Slow down and announce when passing."),
        CyclingTip(icon: "wrench", category: "Maintenance", title: "Regular Service", content: "Schedule a professional tune-up at least once per year for optimal performance."),
        CyclingTip(icon: "shield", category: "Safety", title: "Helmet Fit", content: "Your helmet should sit level, covering your forehead. Replace after any crash."),
        CyclingTip(icon: "link", category: "Maintenance", title: "Chain Wear", content: "Check chain stretch regularly. A worn chain damages expensive cassettes and chainrings."),
        CyclingTip(icon: "sparkles", category: "Maintenance", title: "Clean Bike", content: "Regular cleaning prevents rust and wear. Clean drivetrain first, then frame."),
        CyclingTip(icon: "arrow.left.arrow.right", category: "Road Rules", title: "Hand Signals", content: "Always signal your intentions clearly and early. Make eye contact with drivers.")
    ]
}

#Preview {
    HomeView()
        .environmentObject(DataManager.shared)
}

