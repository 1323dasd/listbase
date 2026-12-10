import SwiftUI
import UIKit

struct ItemDetailView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss

    let itemID: UUID

    @State private var isEditing = false
    @State private var showDeleteConfirm = false

    private var item: LibraryItem? {
        store.items.first { $0.id == itemID }
    }

    var body: some View {
        Group {
            if let item {
                content(for: item)
            } else {
                Text("資料已刪除")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("詳情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let item {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            store.toggleFavorite(item)
                        } label: {
                            Label(item.isFavorite ? "取消收藏" : "加入收藏",
                                  systemImage: item.isFavorite ? "star.slash" : "star")
                        }

                        Button {
                            isEditing = true
                        } label: {
                            Label("編輯", systemImage: "square.and.pencil")
                        }

                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label("刪除", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            if let item {
                ItemEditorView(item: item, initialCategoryID: item.categoryID)
            }
        }
        .confirmationDialog("刪除這筆資料？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("刪除", role: .destructive) {
                if let item {
                    store.delete(item)
                }
                dismiss()
            }
            Button("取消", role: .cancel) {}
        }
    }

    @ViewBuilder
    private func content(for item: LibraryItem) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if item.imageFileName != nil {
                    HeroImage(fileName: item.imageFileName)
                }

                VStack(alignment: .leading, spacing: 6) {
                    if let category = store.category(withID: item.categoryID) {
                        Label(category.name, systemImage: category.symbol)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Text(item.title)
                        .font(.title2)
                        .fontWeight(.semibold)

                    if !item.subtitle.isEmpty {
                        Text(item.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                if item.rating > 0 {
                    RatingStars(rating: item.rating)
                }

                if !item.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(item.tags, id: \.self) { tag in
                                TagChip(text: tag)
                            }
                        }
                    }
                }

                if !item.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("備註")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        Text(item.notes)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("建立於 \(item.createdAt.formatted(date: .numeric, time: .omitted))")
                    Text("更新於 \(item.updatedAt.formatted(date: .numeric, time: .shortened))")
                }
                .font(.caption)
                .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
    }
}

struct RatingStars: View {
    let rating: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .font(.system(size: 12))
                    .foregroundStyle(index <= rating ? Color.orange : Color(.tertiaryLabel))
            }
        }
    }
}

private struct HeroImage: View {
    let fileName: String?

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color(.secondarySystemFill)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .task(id: fileName) {
            image = ImageStore.load(fileName)
        }
    }
}
