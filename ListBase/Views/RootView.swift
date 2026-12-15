import SwiftUI
import UniformTypeIdentifiers

struct RootView: View {
    var body: some View {
        TabView {
            CategoryGridView()
                .tabItem {
                    Label("資料庫", systemImage: "square.grid.2x2")
                }

            NavigationStack {
                ItemListView(scope: .favorites)
            }
            .tabItem {
                Label("收藏", systemImage: "star")
            }

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("設定", systemImage: "gearshape")
            }
        }
    }
}

// MARK: - 設定頁面

struct SettingsView: View {
    @EnvironmentObject private var store: LibraryStore
    @State private var exportURL: URL?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var importError: String?
    @State private var showImportError = false

    var body: some View {
        List {
            Section("資料統計") {
                HStack {
                    Text("分類數")
                    Spacer()
                    Text("\(store.categories.count)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("資料筆數")
                    Spacer()
                    Text("\(store.items.count)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("收藏數")
                    Spacer()
                    Text("\(store.favorites.count)")
                        .foregroundStyle(.secondary)
                }
            }

            Section("備份與匯入") {
                Button {
                    exportData()
                } label: {
                    Label("匯出 JSON 備份", systemImage: "square.and.arrow.up")
                }

                Button {
                    showImporter = true
                } label: {
                    Label("匯入 JSON 備份", systemImage: "square.and.arrow.down")
                }
            }

            Section("關於") {
                HStack {
                    Text("版本")
                    Spacer()
                    Text("1.1.0")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("設定")
        .fileExporter(isPresented: $showExporter, document: exportDocument, contentType: .json) { result in
            switch result {
            case .success(let url):
                exportURL = url
            case .failure:
                break
            }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url):
                do {
                    let data = try Data(contentsOf: url)
                    try store.importJSON(data)
                } catch {
                    importError = "匯入失敗：\(error.localizedDescription)"
                    showImportError = true
                }
            case .failure:
                break
            }
        }
        .alert("匯入失敗", isPresented: $showImportError) {
            Button("確定", role: .cancel) {}
        } message: {
            Text(importError ?? "未知錯誤")
        }
    }

    private var exportDocument: JSONDocument? {
        guard let data = store.exportJSON() else { return nil }
        return JSONDocument(data: data)
    }

    private func exportData() {
        exportURL = nil
        showExporter = true
    }
}

// MARK: - 匯出文件

struct JSONDocument: FileDocument {
    var data: Data

    init(data: Data = Data()) {
        self.data = data
    }

    static var readableContentTypes: [UTType] { [.json] }

    init(configuration: ReadConfiguration) throws {
        guard let fileData = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        data = fileData
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

#Preview {
    RootView()
        .environmentObject(LibraryStore(fileURL: URL(fileURLWithPath: NSTemporaryDirectory() + "preview.json")))
}
