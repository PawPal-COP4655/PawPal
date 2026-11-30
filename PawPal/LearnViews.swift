import SwiftUI
import Foundation

struct LearnSource: Decodable, Identifiable {
    let name: String
    let url: URL
    var id: String { url.absoluteString }
}

struct LearnArticle: Decodable, Identifiable {
    let id: String
    let title: String
    let preview: String
    let category: String
    let imageName: String?
    let imageDescription: String
    let body: String
    let actionHeading: String
    let action: String
    let note: String?
    let urgent: String?
    let faqQuestion: String
    let faqAnswer: String
    let sources: [LearnSource]
    let checkedOn: String
    let activityCategory: String?
    let activityNotes: String?

    var readingMinutes: Int {
        let text = [body, action, note ?? "", urgent ?? "", faqAnswer].joined(separator: " ")
        return max(1, Int(ceil(Double(text.split(whereSeparator: { $0.isWhitespace }).count) / 180)))
    }
}

private enum LearnLibrary {
    static let result: Result<[LearnArticle], Error> = Result {
        guard let url = Bundle.main.url(forResource: "LearnArticles", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode([LearnArticle].self, from: Data(contentsOf: url))
    }
}

struct LearnScreen: View {
    @ObservedObject var store: PawPalStore
    @State private var search = ""
    @State private var selectedCategory = "All"
    private let categories = ["All", "Daily care", "Puppies", "Health & safety"]

    private var articles: [LearnArticle] {
        (try? LearnLibrary.result.get()) ?? []
    }

    private var filteredArticles: [LearnArticle] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return articles.filter { article in
            let matchesCategory = selectedCategory == "All" || article.category == selectedCategory
            let searchableText = [article.title, article.preview, article.category, article.body, article.faqQuestion, article.faqAnswer].joined(separator: " ")
            return matchesCategory && (query.isEmpty || searchableText.localizedCaseInsensitiveContains(query))
        }
    }

    private var featuredArticle: LearnArticle? {
        guard search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return filteredArticles.first { $0.id == "sniff" }
    }

    private var remainingArticles: [LearnArticle] {
        filteredArticles.filter { $0.id != featuredArticle?.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                PawPalBrand()
                PawPalHeader(title: "Learn", subtitle: "Small tips. Happier dogs.")
                searchField
                categoryPicker
                if articles.isEmpty {
                    PawPalEmptyState(
                        symbol: "book.closed",
                        title: "Care tips couldn't be loaded",
                        message: "Reopen the complete PawPal project and check that LearnArticles.json is included in the app."
                    )
                } else if filteredArticles.isEmpty {
                    PawPalEmptyState(
                        symbol: "magnifyingglass",
                        title: "No matching tips",
                        message: "Try a different search or select All."
                    )
                    Button("Clear search and filters") {
                        search = ""
                        selectedCategory = "All"
                    }
                    .fontWeight(.semibold)
                } else {
                    if let featuredArticle {
                        NavigationLink {
                            LearnArticleView(article: featuredArticle, store: store)
                        } label: {
                            featuredCard(featuredArticle)
                        }
                        .buttonStyle(.plain)
                    }
                    Text(search.isEmpty && selectedCategory == "All" ? "Everyday essentials" : "Care tips")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                    ForEach(remainingArticles) { article in
                        NavigationLink {
                            LearnArticleView(article: article, store: store)
                        } label: {
                            LearnArticleRow(article: article)
                        }
                        .buttonStyle(.plain)
                    }
                }
                Text("Care information from veterinary sources. Open an article for its sources and urgent warning signs.")
                    .font(.footnote)
                    .foregroundStyle(PawPalColors.mutedGreen)
            }
            .padding(24)
        }
        .foregroundStyle(PawPalColors.darkGreen)
        .background(PawPalColors.background)
        .toolbar(.hidden, for: .navigationBar)
        .scrollDismissesKeyboard(.interactively)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(PawPalColors.mutedGreen)
            TextField("Search care tips", text: $search)
                .autocorrectionDisabled()
                .accessibilityLabel("Search care tips")
                .submitLabel(.search)
            if !search.isEmpty {
                Button { search = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .accessibilityLabel("Clear search")
            }
        }
        .pawPalField()
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(categories, id: \.self) { category in
                    Button { selectedCategory = category } label: {
                        Text(category)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .foregroundStyle(selectedCategory == category ? PawPalColors.onPrimary : PawPalColors.darkGreen)
                            .background(selectedCategory == category ? PawPalColors.darkGreen : PawPalColors.darkGreen.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selectedCategory == category ? .isSelected : [])
                }
            }
        }
    }

    private func featuredCard(_ article: LearnArticle) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            LearnArtwork(article: article)
                .accessibilityHidden(true)
            Text(article.title)
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text(article.preview)
                .font(.subheadline)
                .foregroundStyle(PawPalColors.mutedGreen)
            HStack {
                Text("\(article.readingMinutes) min read · \(article.sources.first?.name ?? "")")
                    .font(.caption)
                Spacer()
                Image(systemName: "arrow.up.right")
            }
            .foregroundStyle(PawPalColors.mutedGreen)
        }
        .pawPalCard()
    }
}

private struct LearnArticleRow: View {
    let article: LearnArticle
    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            if let imageName = article.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityHidden(true)
            } else {
                TreatCaloriesGraphic(compact: true)
                    .frame(width: 72, height: 72)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(article.title)
                    .font(.system(.headline, design: .rounded))
                Text(article.preview)
                    .font(.caption)
                    .foregroundStyle(PawPalColors.mutedGreen)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .accessibilityHidden(true)
        }
        .pawPalCard()
    }
}

private struct LearnArticleView: View {
    let article: LearnArticle
    @ObservedObject var store: PawPalStore
    @State private var faqIsExpanded = false
    @Environment(\.openURL) private var openURL
    @State private var sourceNotice: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                LearnArtwork(article: article)
                VStack(alignment: .leading, spacing: 10) {
                    Text(article.category.uppercased())
                        .font(.caption.weight(.semibold))
                        .tracking(2)
                        .foregroundStyle(PawPalColors.pendingBrown)
                    Text(article.title)
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    Label("\(article.readingMinutes) min read", systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(PawPalColors.mutedGreen)
                }
                Text(article.body)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 10) {
                    Text(article.actionHeading)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                    Text(article.action)
                }
                if let urgent = article.urgent {
                    Label {
                        Text(urgent).font(.subheadline.weight(.semibold))
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill")
                    }
                    .padding(18)
                    .foregroundStyle(Color(red: 0.55, green: 0.15, blue: 0.12))
                    .background(Color.red.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
                }
                if let note = article.note {
                    Label(note, systemImage: "info.circle")
                        .font(.subheadline)
                        .padding(18)
                        .background(PawPalColors.gold.opacity(0.2), in: RoundedRectangle(cornerRadius: 18))
                }
                DisclosureGroup(isExpanded: $faqIsExpanded) {
                    Text(article.faqAnswer)
                        .font(.subheadline)
                        .padding(.top, 12)
                        .fixedSize(horizontal: false, vertical: true)
                } label: {
                    Text(article.faqQuestion).font(.headline)
                }
                .pawPalCard()
                sourceCard
                if let categoryName = article.activityCategory,
                   let category = ActivityCategory(rawValue: categoryName) {
                    NavigationLink {
                        AddActivityView(store: store, initialCategory: category, initialNotes: article.activityNotes ?? "")
                    } label: {
                        Label("Add a care activity", systemImage: "plus")
                    }
                    .buttonStyle(PawPalPrimaryButtonStyle())
                }
            }
            .padding(24)
        }
        .foregroundStyle(PawPalColors.darkGreen)
        .background(PawPalColors.background)
        .tint(PawPalColors.darkGreen)
        .navigationTitle("Learn")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .alert("Source link", isPresented: Binding(
            get: { sourceNotice != nil },
            set: { if !$0 { sourceNotice = nil } }
        )) {
            Button("OK") { sourceNotice = nil }
        } message: {
            Text(sourceNotice ?? "")
        }
    }

    private var sourceCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Original guidance").font(.headline)
            ForEach(article.sources) { source in
                Button {
                    openURL(source.url) { accepted in
                        if !accepted {
                            sourceNotice = "This source couldn't be opened. Check your device's browser settings."
                        }
                    }
                } label: {
                    HStack {
                        Text(source.name).multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                    }
                }
                .font(.subheadline.weight(.semibold))
                .accessibilityHint("Opens original guidance in your browser")
            }
            Text("Source checked \(article.checkedOn)")
                .font(.caption)
                .foregroundStyle(PawPalColors.mutedGreen)
        }
        .pawPalCard()
    }
}

private struct LearnArtwork: View {
    let article: LearnArticle
    var body: some View {
        Group {
            if let imageName = article.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
            } else {
                TreatCaloriesGraphic()
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(PawPalColors.surface)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(article.imageDescription)
    }
}

private struct TreatCaloriesGraphic: View {
    var compact = false
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle().stroke(PawPalColors.gold, lineWidth: compact ? 10 : 24)
                Circle()
                    .trim(from: 0, to: 0.9)
                    .stroke(PawPalColors.darkGreen, style: StrokeStyle(lineWidth: compact ? 10 : 24, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
                Image(systemName: "fork.knife")
                    .font(compact ? .title3 : .largeTitle)
                    .foregroundStyle(PawPalColors.darkGreen)
            }
            .padding(compact ? 7 : 14)
            .frame(width: compact ? 72 : 170, height: compact ? 72 : 170)
            if !compact {
                VStack(alignment: .leading, spacing: 10) {
                    Label("At least 90% complete, balanced food", systemImage: "circle.fill")
                        .foregroundStyle(PawPalColors.darkGreen)
                    Label("At most 10% treats and extras", systemImage: "circle.fill")
                        .foregroundStyle(PawPalColors.pendingBrown)
                    Text("Share of daily calories")
                        .font(.caption)
                        .foregroundStyle(PawPalColors.mutedGreen)
                }
                .font(.subheadline.weight(.medium))
            }
        }
    }
}
