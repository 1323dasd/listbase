import Foundation
import UIKit

/// 圖片存在 Application Support/Images 底下，資料只保存檔名
enum ImageStore {
    private static var directory: URL {
        let manager = FileManager.default
        let base = manager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let folder = base.appendingPathComponent("Images", isDirectory: true)
        if !manager.fileExists(atPath: folder.path) {
            try? manager.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder
    }

    /// 寫入圖片，回傳檔名；失敗回傳 nil
    static func save(_ data: Data, for id: UUID) -> String? {
        guard let image = UIImage(data: data),
              let jpeg = image.jpegData(compressionQuality: 0.8) else { return nil }

        let stamp = Int(Date().timeIntervalSince1970)
        let fileName = "\(id.uuidString)-\(stamp).jpg"
        let url = directory.appendingPathComponent(fileName)
        do {
            try jpeg.write(to: url, options: .atomic)
            return fileName
        } catch {
            return nil
        }
    }

    static func load(_ fileName: String?) -> UIImage? {
        guard let fileName else { return nil }
        let url = directory.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func delete(_ fileName: String?) {
        guard let fileName else { return }
        try? FileManager.default.removeItem(at: directory.appendingPathComponent(fileName))
    }
}
