import SwiftUI
import UIKit

enum ItemScope: Hashable {
    case all
    case favorites
    case category(LibraryCategory)

    var title: String {
        switch self {
        case .all:
            return "全部資料"
        case .favorites:
            return "收藏"
        case .category(let category):
            return category.name
        }
    }
}

struct ItemListView: View {
    @EnvironmentObject private var store: LibraryStore

    let scope: ItemScope

    @State private var searchText = ""
    @State private var isCreatingItem = false

    private var baseItems: [LibraryItem] {
        switch scope {
        case .all:
            return store.sortedItems
        case .favorites:
            return store.favorites
        case .category(let category):
            return store.items(inCategory: category)
        }
    }

    private var visibleItems: [LibraryItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return baseItems }
        return baseItems.filter { item in
            item.title.localizedCaseInsensitiveContains(query)
                || item.subtitle.localizedCaseInsensitiveContains(query)
                || item.notes.localizedCaseInsensitiveContains(query)
                || item.tags.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    private var defaultCategoryID: UUID? {
        switch scope {
        case .category(let category):
            return category.id
        default:
            return store.categories.first?.id
        }
    }

    var body: some View {
        Group {
            if baseItems.isEmpty {
                emptyState
            } else if visibleItems.isEmpty {
                Text("找不到符合「\(searchText)」的資料")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(visibleItems) { item in
                        NavigationLink {
                            ItemDetailView(itemID: item.id)
                        } label: {
                            ItemRow(item: item)
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                store.toggleFavorite(item)
                            } label: {
                                Label(item.isFavorite ? "取消收藏" : "收藏",
                                      systemImage: item.isFavorite ? "star.slash" : "star")
                            }
                            .tint(.orange)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                store.delete(item)
                            } label: {
                                Label("刪除", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(scope.title)
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "搜尋標題、標籤或備註")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isCreatingItem = true
                } label: {
                    Image(systemName: "plus")
                }
                .disabled(store.categories.isEmpty)
            }
        }
        .sheet(isPresented: $isCreatingItem) {
            ItemEditorView(item: nil, initialCategoryID: defaultCategoryID)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: scope == .favorites ? "star" : "tray")
                .font(.system(size: 28))
                .foregroundStyle(.tertiary)

            Text(scope == .favorites ? "還沒有收藏的資料" : "這個清單還沒有資料")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if scope != .favorites {
                Button("新增第一筆") {
                    isCreatingItem = true
                }
                .font(.subheadline)
                .disabled(store.categories.isEmpty)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ItemRow: View {
    let item: LibraryItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if item.imageFileName != nil {
                ItemThumbnail(fileName: item.imageFileName)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(item.title)
                        .font(.body)
                        .lineLimit(1)

                    if item.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.orange)
                    }

                    Spacer(minLength: 0)
                }

                if !item.subtitle.isEmpty {
                    Text(item.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                if !item.tags.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(item.tags.prefix(3), id: \.self) { tag in
                            TagChip(text: tag)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct ItemThumbnail: View {
    let fileName: String?

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color(.tertiarySystemFill)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    )
            }
        }
        .frame(width: 48, height: 48)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .task(id: fileName) {
            image = ImageStore.load(fileName)
        }
    }
}

struct TagChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 6))
    }
}
