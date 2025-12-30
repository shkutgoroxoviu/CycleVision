import SwiftUI

struct GuideView: View {
    @State private var searchText = ""
    @State private var selectedSection: GuideSection?
    @State private var selectedArticle: GuideArticle?
    
    var filteredSections: [GuideSection] {
        if searchText.isEmpty {
            return GuideContent.sections
        }
        
        return GuideContent.sections.compactMap { section in
            let filteredArticles = section.articles.filter { article in
                article.title.localizedCaseInsensitiveContains(searchText) ||
                article.content.localizedCaseInsensitiveContains(searchText)
            }
            
            if filteredArticles.isEmpty && !section.title.localizedCaseInsensitiveContains(searchText) {
                return nil
            }
            
            return GuideSection(
                title: section.title,
                icon: section.icon,
                articles: filteredArticles.isEmpty ? section.articles : filteredArticles
            )
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Search bar
                        searchBar
                        
                        // Sections
                        ForEach(filteredSections) { section in
                            SectionCard(section: section, selectedArticle: $selectedArticle)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Guide")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedArticle) { article in
                GuideDetailView(article: article)
            }
        }
    }
    
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
            
            TextField("Search guides...", text: $searchText)
                .font(.system(size: 16))
            
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
        }
        .padding(14)
        .background(AppTheme.cardBackground)
        .cornerRadius(12)
        .shadow(color: AppTheme.deepOrange.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

struct SectionCard: View {
    let section: GuideSection
    @Binding var selectedArticle: GuideArticle?
    @State private var isExpanded = true
    
    var body: some View {
        VStack(spacing: 0) {
            // Section header
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(AppTheme.primaryGradient)
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: section.icon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(section.title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                        
                        Text("\(section.articles.count) articles")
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
            
            // Articles list
            if isExpanded {
                Divider()
                    .padding(.horizontal, 16)
                
                VStack(spacing: 0) {
                    ForEach(section.articles) { article in
                        Button(action: {
                            selectedArticle = article
                        }) {
                            ArticleRow(article: article)
                        }
                        .buttonStyle(.plain)
                        
                        if article.id != section.articles.last?.id {
                            Divider()
                                .padding(.leading, 58)
                        }
                    }
                }
            }
        }
        .cardStyle()
    }
}

struct ArticleRow: View {
    let article: GuideArticle
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryOrange.opacity(0.12))
                    .frame(width: 40, height: 40)
                
                Image(systemName: "doc.text")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AppTheme.primaryOrange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(article.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(article.content)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    GuideView()
        .environmentObject(DataManager.shared)
}

