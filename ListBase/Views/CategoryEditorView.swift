import SwiftUI

struct CategoryEditorView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss

    private let category: LibraryCategory?

    @State private var name: String
    @State private var symbol: String
    @State private var showDeleteConfirm = false

    private let symbols = [
        "square.stack", "lightbulb", "book", "film", "fork.knife",
        "mappin.and.ellipse", "cart", "leaf", "music.note", "camera",
        "heart", "gamecontroller", "hammer", "graduationcap", "briefcase",
        "figure.walk", "airplane", "bag"
    ]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    init(category: LibraryCategory?) {
        self.category = category
        _name = State(initialValue: category?.name ?? "")
        _symbol = State(initialValue: category?.symbol ?? "square.stack")
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("分類名稱", text: $name)
                }

                Section("圖示") {
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(symbols, id: \.self) { symbolName in
                            Button {
                                symbol = symbolName
                            } label: {
                                Image(systemName: symbolName)
                                    .font(.system(size: 17))
                                    .foregroundStyle(symbol == symbolName ? Color.accentColor : Color.secondary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 40)
                                    .background(
                                        symbol == symbolName
                                            ? Color.accentColor.opacity(0.15)
                                            : Color(.tertiarySystemFill),
                                        in: RoundedRectangle(cornerRadius: 8)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                if category != nil {
                    Section {
                        Button("刪除分類", role: .destructive) {
                            showDeleteConfirm = true
                        }
                    } footer: {
                        Text("刪除分類會同時刪除該分類底下的所有資料。")
                    }
                }
            }
            .navigationTitle(category == nil ? "新增分類" : "編輯分類")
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
                    .disabled(trimmedName.isEmpty)
                }
            }
            .confirmationDialog("確定刪除「\(name)」？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("刪除分類與資料", role: .destructive) {
                    if let category {
                        store.delete(category)
                    }
                    dismiss()
                }
                Button("取消", role: .cancel) {}
            }
        }
    }

    private func save() {
        var value = category ?? LibraryCategory(name: "")
        value.name = trimmedName
        value.symbol = symbol
        store.save(value)
        dismiss()
    }
}
