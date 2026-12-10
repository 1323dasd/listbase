import SwiftUI

private enum EditorSheet: Identifiable {
    case createCategory
    case editCategory(LibraryCategory)
    case createItem

    var id: String {
        switch self {
        case .createCategory:
            return "createCategory"
        case .editCategory(let category):
            return "editCategory-\(category.id)"
        case .createItem:
            return "createItem"
        }
    }
}

struct CategoryGridView: View {
    @EnvironmentObject private var store: LibraryStore

    @State private var editorSheet: EditorSheet?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("\(store.categories.count) 個分類 · \(store.items.count) 筆資料")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    allItemsLink

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(store.categories) { category in
                            NavigationLink {
                                ItemListView(scope: .category(category))
                            } label: {
                                CategoryCard(category: category, count: store.items(inCategory: category).count)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button {
                                    editorSheet = .editCategory(category)
                                } label: {
                                    Label("編輯分類", systemImage: "square.and.pencil")
                                }
                            }
                        }

                        Button {
                            editorSheet = .createCategory
                        } label: {
                            AddCategoryCard()
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("資料庫")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            editorSheet = .createItem
                        } label: {
                            Label("新增資料", systemImage: "plus.square")
                        }
                        .disabled(store.categories.isEmpty)

                        Button {
                            editorSheet = .createCategory
                        } label: {
                            Label("新增分類", systemImage: "folder.badge.plus")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $editorSheet) { sheet in
                switch sheet {
                case .createCategory:
                    CategoryEditorView(category: nil)
                case .editCategory(let category):
                    CategoryEditorView(category: category)
                case .createItem:
                    ItemEditorView(item: nil, initialCategoryID: store.categories.first?.id)
                }
            }
        }
    }

    private var allItemsLink: some View {
        NavigationLink {
            ItemListView(scope: .all)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "tray.full")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 32, height: 32)
                    .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

                Text("全部資料")
                    .font(.subheadline)

                Spacer(minLength: 8)

                Text("\(store.items.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

private struct CategoryCard: View {
    let category: LibraryCategory
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: category.symbol)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 32, height: 32)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(category.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text("\(count) 筆")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct AddCategoryCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 32, height: 32)
                .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 8))

            Text("新增分類")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color(.separator), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
        )
    }
}

#Preview {
    CategoryGridView()
        .environmentObject(LibraryStore(fileURL: URL(fileURLWithPath: NSTemporaryDirectory() + "preview.json")))
}
