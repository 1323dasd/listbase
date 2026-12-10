import Foundation

/// 首次啟動時的示範內容，之後所有修改都會寫回本機 JSON
enum SampleData {
    static let categories: [LibraryCategory] = [
        LibraryCategory(name: "想法", symbol: "lightbulb", sortIndex: 0),
        LibraryCategory(name: "閱讀", symbol: "book", sortIndex: 1),
        LibraryCategory(name: "地點", symbol: "mappin.and.ellipse", sortIndex: 2),
        LibraryCategory(name: "工具", symbol: "hammer", sortIndex: 3)
    ]

    static func items(categories: [LibraryCategory]) -> [LibraryItem] {
        guard categories.count >= 4 else { return [] }
        let ideas = categories[0].id
        let reading = categories[1].id
        let places = categories[2].id
        let tools = categories[3].id

        return [
            LibraryItem(categoryID: ideas, title: "把常用清單集中成一個 App",
                         subtitle: "先做最小可用版本",
                         notes: "只保留分類、項目、搜尋、收藏四件事，其餘之後再加。",
                         tags: ["產品", "優先"], rating: 4),
            LibraryItem(categoryID: ideas, title: "每週整理一次資料",
                         subtitle: "刪掉不再需要的內容",
                         tags: ["習慣"], rating: 3),
            LibraryItem(categoryID: ideas, title: "加入匯出功能",
                         subtitle: "備份成 JSON 或文字",
                         tags: ["功能"]),
            LibraryItem(categoryID: reading, title: "設計的日常",
                         subtitle: "USBORNE",
                         notes: "重點是版面留白與對齊，不要堆裝飾。",
                         tags: ["設計"], rating: 5, isFavorite: true),
            LibraryItem(categoryID: reading, title: "原子習慣",
                         subtitle: "James Clear",
                         tags: ["習慣"], rating: 4),
            LibraryItem(categoryID: reading, title: "深度工作",
                         subtitle: "Cal Newport",
                         tags: ["工作"], rating: 3),
            LibraryItem(categoryID: places, title: "巷口的咖啡店",
                         subtitle: "安靜、有插座",
                         notes: "平日下午人少，適合看書。",
                         tags: ["咖啡"], rating: 4, isFavorite: true),
            LibraryItem(categoryID: places, title: "河堤散步路線",
                         subtitle: "黃昏時走一圈",
                         tags: ["運動", "散步"], rating: 3),
            LibraryItem(categoryID: tools, title: "Xcode",
                         subtitle: "原生開發環境",
                         tags: ["開發"]),
            LibraryItem(categoryID: tools, title: "Figma",
                         subtitle: "介面草稿",
                         tags: ["設計"]),
            LibraryItem(categoryID: tools, title: "備忘錄",
                         subtitle: "隨手記想法",
                         tags: ["日常"], rating: 2)
        ]
    }
}
