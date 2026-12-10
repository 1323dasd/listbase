import SwiftUI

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
        }
    }
}

#Preview {
    RootView()
        .environmentObject(LibraryStore(fileURL: URL(fileURLWithPath: NSTemporaryDirectory() + "preview.json")))
}
