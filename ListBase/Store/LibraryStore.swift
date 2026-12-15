import Combine
import Foundation

/// 資料儲存：全部內容存在單一 JSON 檔（Application Support/library.json）
final class LibraryStore: ObservableObject {
    @Published private(set) var categories: [LibraryCategory] = []
    @Published private(set) var items: [LibraryItem] = []

    private struct Payload: Codable {
        var categories: [LibraryCategory]
        var items: [LibraryItem]
    }

    private let fileURL: URL

    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? LibraryStore.defaultFileURL()
        load()
    }

    private static func defaultFileURL() -> URL {
        let manager = FileManager.default
        let directory = manager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? manager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appendingPathComponent("library.json")
    }

    // MARK: - 查詢

    func items(inCategory category: LibraryCategory) -> [LibraryItem] {
        items
            .filter { $0.categoryID == category.id }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    var sortedItems: [LibraryItem] {
        items.sorted { $0.updatedAt > $1.updatedAt }
    }

    var favorites: [LibraryItem] {
        items
            .filter { $0.isFavorite }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    func category(withID id: UUID) -> LibraryCategory? {
        categories.first { $0.id == id }
    }

    // MARK: - 寫入

    func save(_ item: LibraryItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
        } else {
            items.append(item)
        }
        persist()
    }

    func delete(_ item: LibraryItem) {
        ImageStore.delete(item.imageFileName)
        items.removeAll { $0.id == item.id }
        persist()
    }

    func toggleFavorite(_ item: LibraryItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isFavorite.toggle()
        items[index].updatedAt = Date()
        persist()
    }

    func save(_ category: LibraryCategory) {
        if let index = categories.firstIndex(where: { $0.id == category.id }) {
            categories[index] = category
        } else {
            var newCategory = category
            newCategory.sortIndex = (categories.map(\.sortIndex).max() ?? -1) + 1
            categories.append(newCategory)
        }
        categories.sort { $0.sortIndex < $1.sortIndex }
        persist()
    }

    /// 刪除分類時，一併刪除該分類底下的所有資料
    func delete(_ category: LibraryCategory) {
        items.removeAll { $0.categoryID == category.id }
        categories.removeAll { $0.id == category.id }
        persist()
    }

    // MARK: - 匯出 / 匯入

    /// 匯出為 JSON Data（用於分享或備份）
    func exportJSON() -> Data? {
        let payload = Payload(categories: categories, items: items)
        return try? JSONEncoder().encode(payload)
    }

    /// 從 JSON Data 匯入（會覆蓋現有資料）
    func importJSON(_ data: Data) throws {
        let payload = try JSONDecoder().decode(Payload.self, from: data)
        // 刪除舊圖片
        for item in items {
            ImageStore.delete(item.imageFileName)
        }
        categories = payload.categories.sorted { $0.sortIndex < $1.sortIndex }
        items = payload.items
        persist()
    }

    /// 依據分數、標題、建立時間等排序
    func sortedItems(sortBy: SortOption) -> [LibraryItem] {
        switch sortBy {
        case .updatedAt:
            return items.sorted { $0.updatedAt > $1.updatedAt }
        case .createdAt:
            return items.sorted { $0.createdAt > $1.createdAt }
        case .rating:
            return items.sorted { ($0.rating, $0.updatedAt) > ($1.rating, $1.updatedAt) }
        case .title:
            return items.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }

    enum SortOption: String, CaseIterable, Identifiable {
        case updatedAt
        case createdAt
        case rating
        case title

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .updatedAt: return "最近更新"
            case .createdAt: return "建立時間"
            case .rating: return "評分最高"
            case .title: return "標題"
            }
        }
    }

    // MARK: - 讀寫檔案

    private func load() {
        if let data = try? Data(contentsOf: fileURL),
           let payload = try? JSONDecoder().decode(Payload.self, from: data) {
            categories = payload.categories.sorted { $0.sortIndex < $1.sortIndex }
            items = payload.items
            return
        }

        categories = SampleData.categories
        items = SampleData.items(categories: categories)
        persist()
    }

    private func persist() {
        let payload = Payload(categories: categories, items: items)
        guard let data = try? JSONEncoder().encode(payload) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
