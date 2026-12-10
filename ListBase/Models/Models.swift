import Foundation

/// 資料分類
struct LibraryCategory: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var symbol: String = "square.stack"
    var sortIndex: Int = 0
}

/// 單筆資料
struct LibraryItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var categoryID: UUID
    var title: String
    var subtitle: String = ""
    var notes: String = ""
    var tags: [String] = []
    var rating: Int = 0
    var isFavorite: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var imageFileName: String? = nil
}
