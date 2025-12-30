import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "🚴",
            title: "Track Your Bikes",
            description: "Keep detailed records of all your bicycles in one place. Log specifications, purchase details, and track total distance for each bike."
        ),
        OnboardingPage(
            icon: "🔧",
            title: "Maintenance Log",
            description: "Never miss a service again. Record all maintenance activities, set reminders, and keep your bikes in perfect condition."
        ),
        OnboardingPage(
            icon: "✅",
            title: "Smart Checklists",
            description: "Use pre-built checklists for pre-ride safety checks, maintenance tasks, and touring preparation. Create custom lists for your specific needs."
        ),
        OnboardingPage(
            icon: "📚",
            title: "Cycling Guide",
            description: "Access comprehensive guides about bike types, components, maintenance tips, and safety practices. Learn everything about cycling."
        ),
        OnboardingPage(
            icon: "🌟",
            title: "Ready to Ride",
            description: "You're all set! Start adding your bikes and take control of your cycling experience. Every ride starts with a well-maintained bike."
        )
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        AppTheme.lightYellow,
                        AppTheme.backgroundPrimary
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Page content
                    TabView(selection: $currentPage) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            OnboardingPageView(page: pages[index])
                                .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(height: geometry.size.height * 0.7)
                    
                    Spacer()
                    
                    // Page indicators
                    HStack(spacing: 10) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? AppTheme.primaryOrange : AppTheme.primaryOrange.opacity(0.3))
                                .frame(width: index == currentPage ? 12 : 8, height: index == currentPage ? 12 : 8)
                                .animation(.easeInOut(duration: 0.2), value: currentPage)
                        }
                    }
                    .padding(.bottom, 30)
                    
                    // Navigation buttons
                    VStack(spacing: 16) {
                        if currentPage == pages.count - 1 {
                            Button(action: {
                                withAnimation {
                                    dataManager.completeOnboarding()
                                }
                            }) {
                                Text("Get Started")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        } else {
                            Button(action: {
                                withAnimation {
                                    currentPage += 1
                                }
                            }) {
                                Text("Continue")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                        
                        if currentPage < pages.count - 1 {
                            Button(action: {
                                withAnimation {
                                    dataManager.completeOnboarding()
                                }
                            }) {
                                Text("Skip")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, geometry.safeAreaInsets.bottom > 0 ? 20 : 40)
                }
            }
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Icon container
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 140, height: 140)
                    .shadow(color: AppTheme.primaryOrange.opacity(0.3), radius: 20, x: 0, y: 10)
                
                Text(page.icon)
                    .font(.system(size: 70))
            }
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.system(size: 17))
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    OnboardingView()
        .environmentObject(DataManager.shared)
}

