import SwiftUI

struct FavoritesView: View {
    @State private var items: [ClipItem] = []
    @State private var searchText = ""
    @State private var editingItem: ClipItem?
    @State private var draftText = ""
    @State private var showNewSheet = false
    @State private var newText = ""

    private var filtered: [ClipItem] {
        searchText.isEmpty
            ? items
            : items.filter { $0.text.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                if filtered.isEmpty {
                    ContentUnavailableView(
                        "还没有收藏",
                        systemImage: "star",
                        description: Text("在键盘或最近列表里点星标，即可收藏常用内容。")
                    )
                } else {
                    ForEach(filtered) { item in
                        ClipRow(item: item, isFavorite: true) {
                            ClipStore.shared.toggleFavorite(text: item.text)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingItem = item
                            draftText = item.text
                        }
                    }
                    .onDelete { indexSet in
                        let ids = indexSet.compactMap { filtered[$0].id }
                        for id in ids {
                            ClipStore.shared.deleteFavorite(id: id)
                        }
                    }
                }
            }
            .navigationTitle("收藏")
            .searchable(text: $searchText, prompt: "搜索收藏")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newText = ""
                        showNewSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $editingItem) { item in
                ClipEditSheet(title: "编辑收藏", text: $draftText) {
                    ClipStore.shared.updateFavorite(id: item.id, text: draftText)
                }
            }
            .sheet(isPresented: $showNewSheet) {
                ClipEditSheet(title: "新增收藏", text: $newText) {
                    ClipStore.shared.toggleFavorite(text: newText)
                    newText = ""
                }
            }
            .clipRefresh {
                ClipStore.shared.reload()
                items = ClipStore.shared.favorites
            }
        }
    }
}
