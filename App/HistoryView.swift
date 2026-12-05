import SwiftUI
import UIKit

struct HistoryView: View {
    @State private var items: [ClipItem] = []
    @State private var searchText = ""
    @State private var showClearConfirm = false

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
                        "还没有复制记录",
                        systemImage: "clipboard",
                        description: Text("复制一段文字后，打开剪贴板键盘即可自动记录。")
                    )
                } else {
                    ForEach(filtered) { item in
                        ClipRow(
                            item: item,
                            isFavorite: ClipStore.shared.isFavorite(text: item.text)
                        ) {
                            ClipStore.shared.toggleFavorite(text: item.text)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            UIPasteboard.general.string = item.text
                        }
                    }
                    .onDelete { indexSet in
                        let ids = indexSet.compactMap { filtered[$0].id }
                        for id in ids {
                            ClipStore.shared.deleteHistory(id: id)
                        }
                    }
                }
            }
            .navigationTitle("最近复制")
            .searchable(text: $searchText, prompt: "搜索记录")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("清空") { showClearConfirm = true }
                        .disabled(items.isEmpty)
                }
            }
            .confirmationDialog("清空所有复制记录？", isPresented: $showClearConfirm) {
                Button("清空", role: .destructive) {
                    ClipStore.shared.clearHistory()
                }
                Button("取消", role: .cancel) {}
            }
            .clipRefresh {
                ClipStore.shared.reload()
                items = ClipStore.shared.history
            }
        }
    }
}
