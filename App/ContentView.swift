import SwiftUI
import UIKit

struct ContentView: View {
    var body: some View {
        TabView {
            HistoryView()
                .tabItem {
                    Label("最近", systemImage: "clock")
                }
            FavoritesView()
                .tabItem {
                    Label("收藏", systemImage: "star")
                }
            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
        }
    }
}

/// 主 App 从后台回到前台，或数据被键盘扩展改动后，重新读取共享存储。
struct ClipRefresh: ViewModifier {
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .onAppear(perform: action)
            .onReceive(
                NotificationCenter.default.publisher(for: .clipStoreDidChange)
            ) { _ in
                action()
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: UIApplication.didBecomeActiveNotification
                )
            ) { _ in
                action()
            }
    }
}

extension View {
    func clipRefresh(_ action: @escaping () -> Void) -> some View {
        modifier(ClipRefresh(action: action))
    }
}

/// 最近列表与收藏列表共用的行视图。点击行为由外层决定。
struct ClipRow: View {
    let item: ClipItem
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.text)
                    .font(.body)
                    .lineLimit(3)
                Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .foregroundStyle(isFavorite ? .yellow : .secondary)
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 2)
    }
}

/// 新增/编辑收藏的输入面板。
struct ClipEditSheet: View {
    let title: String
    @Binding var text: String
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("内容") {
                    TextEditor(text: $text)
                        .frame(minHeight: 130)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave()
                        dismiss()
                    }
                    .disabled(ClipStore.sanitized(text).isEmpty)
                }
            }
        }
    }
}
