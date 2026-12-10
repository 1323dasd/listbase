import PhotosUI
import SwiftUI
import UIKit

struct ItemEditorView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss

    private let item: LibraryItem?

    @State private var title: String
    @State private var subtitle: String
    @State private var notes: String
    @State private var tagsText: String
    @State private var rating: Int
    @State private var isFavorite: Bool
    @State private var categoryID: UUID?

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var pickedImageData: Data?
    @State private var existingImage: UIImage?
    @State private var removeImage = false

    init(item: LibraryItem?, initialCategoryID: UUID?) {
        self.item = item
        _title = State(initialValue: item?.title ?? "")
        _subtitle = State(initialValue: item?.subtitle ?? "")
        _notes = State(initialValue: item?.notes ?? "")
        _tagsText = State(initialValue: item?.tags.joined(separator: ", ") ?? "")
        _rating = State(initialValue: item?.rating ?? 0)
        _isFavorite = State(initialValue: item?.isFavorite ?? false)
        _categoryID = State(initialValue: item?.categoryID ?? initialCategoryID)
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var previewImage: UIImage? {
        if removeImage { return nil }
        if let pickedImageData, let image = UIImage(data: pickedImageData) {
            return image
        }
        return existingImage
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("名稱", text: $title)
                    TextField("副標題（可留空）", text: $subtitle)
                }

                Section("圖片") {
                    if let previewImage {
                        Image(uiImage: previewImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .listRowInsets(EdgeInsets())
                    }

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(previewImage == nil ? "選擇圖片" : "更換圖片", systemImage: "photo")
                    }

                    if previewImage != nil {
                        Button("移除圖片", role: .destructive) {
                            pickedImageData = nil
                            selectedPhoto = nil
                            existingImage = nil
                            removeImage = true
                        }
                    }
                }

                Section {
                    Picker("分類", selection: $categoryID) {
                        ForEach(store.categories) { category in
                            Text(category.name).tag(Optional(category.id))
                        }
                    }
                }

                Section("評分") {
                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { index in
                            Button {
                                rating = (rating == index) ? 0 : index
                            } label: {
                                Image(systemName: index <= rating ? "star.fill" : "star")
                                    .font(.system(size: 22))
                                    .foregroundStyle(index <= rating ? Color.orange : Color(.tertiaryLabel))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("標籤") {
                    TextField("以逗號分隔，例如：咖啡, 甜點", text: $tagsText)
                }

                Section("備註") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 120)
                }

                Section {
                    Toggle("加入收藏", isOn: $isFavorite)
                }
            }
            .navigationTitle(item == nil ? "新增資料" : "編輯資料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        save()
                    }
                    .disabled(trimmedTitle.isEmpty || categoryID == nil)
                }
            }
            .task {
                existingImage = ImageStore.load(item?.imageFileName)
            }
            .onChange(of: selectedPhoto) { newValue in
                guard let newValue else { return }
                Task {
                    let data = try? await newValue.loadTransferable(type: Data.self)
                    await MainActor.run {
                        if let data {
                            pickedImageData = data
                            removeImage = false
                        }
                    }
                }
            }
        }
    }

    private func save() {
        let tags = tagsText
            .split(whereSeparator: { $0 == "," || $0 == "，" || $0 == "、" })
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        var value = item ?? LibraryItem(categoryID: categoryID ?? UUID(), title: "")
        value.categoryID = categoryID ?? value.categoryID
        value.title = trimmedTitle
        value.subtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        value.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        value.tags = tags
        value.rating = rating
        value.isFavorite = isFavorite
        value.updatedAt = Date()

        let oldFileName = value.imageFileName
        if removeImage {
            ImageStore.delete(oldFileName)
            value.imageFileName = nil
        } else if let pickedImageData, let newFileName = ImageStore.save(pickedImageData, for: value.id) {
            if let oldFileName, oldFileName != newFileName {
                ImageStore.delete(oldFileName)
            }
            value.imageFileName = newFileName
        }

        store.save(value)
        dismiss()
    }
}
