import SwiftUI

struct GuideDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let article: GuideArticle
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(AppTheme.primaryGradient)
                                    .frame(height: 140)
                                
                                Image(systemName: "bicycle")
                                    .font(.system(size: 60, weight: .light))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            
                            Text(article.title)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                        }
                        
                        // Content
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Overview")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            
                            Text(article.content)
                                .font(.system(size: 16))
                                .foregroundColor(AppTheme.textSecondary)
                                .lineSpacing(6)
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .cardStyle()
                        
                        // Tips section
                        if !article.tips.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack(spacing: 10) {
                                    Image(systemName: "lightbulb.fill")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(AppTheme.goldenYellow)
                                    
                                    Text("Key Points")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(AppTheme.textPrimary)
                                }
                                
                                VStack(spacing: 0) {
                                    ForEach(Array(article.tips.enumerated()), id: \.offset) { index, tip in
                                        TipRow(tip: tip, index: index + 1)
                                        
                                        if index < article.tips.count - 1 {
                                            Divider()
                                                .padding(.leading, 44)
                                        }
                                    }
                                }
                                .cardStyle()
                            }
                        }
                        
                        // Related reading suggestion
                        relatedSection
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(AppTheme.primaryOrange)
                }
            }
        }
    }
    
    private var relatedSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Continue Learning")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(suggestedArticles) { suggestion in
                        SuggestionCard(article: suggestion)
                    }
                }
            }
        }
    }
    
    private var suggestedArticles: [GuideArticle] {
        // Get random articles from other sections
        let allArticles = GuideContent.sections.flatMap { $0.articles }
        let otherArticles = allArticles.filter { $0.id != article.id }
        return Array(otherArticles.shuffled().prefix(3))
    }
}

struct TipRow: View {
    let tip: String
    let index: Int
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.goldenYellow.opacity(0.15))
                    .frame(width: 28, height: 28)
                
                Text("\(index)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppTheme.goldenYellow)
            }
            
            Text(tip)
                .font(.system(size: 15))
                .foregroundColor(AppTheme.textPrimary)
                .lineSpacing(4)
            
            Spacer()
        }
        .padding(14)
    }
}

struct SuggestionCard: View {
    let article: GuideArticle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.primaryOrange.opacity(0.12))
                    .frame(height: 80)
                
                Image(systemName: "doc.text")
                    .font(.system(size: 28, weight: .light))
                    .foregroundColor(AppTheme.primaryOrange)
            }
            
            Text(article.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(2)
            
            Text(article.content)
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(2)
        }
        .frame(width: 160)
        .padding(14)
        .background(AppTheme.cardBackground)
        .cornerRadius(14)
        .shadow(color: AppTheme.deepOrange.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    GuideDetailView(article: GuideArticle(
        title: "Road Bikes",
        content: "Road bikes are designed for speed and efficiency on paved surfaces. They feature lightweight frames, narrow tires (23-28mm), drop handlebars, and aggressive geometry that positions the rider in an aerodynamic posture.",
        tips: [
            "Best for: Long-distance riding, racing, fitness",
            "Typical tire width: 23-32mm",
            "Frame materials: Carbon fiber, aluminum, steel",
            "Consider endurance geometry for comfort"
        ]
    ))
}

