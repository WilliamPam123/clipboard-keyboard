import Foundation

#if canImport(UIKit)
import UIKit
#endif

/// 主 App 与键盘扩展共用的数据层。
/// 数据通过 App Group 的 UserDefaults 共享，两个进程各自持有一份内存快照。
final class ClipStore {
    static let shared = ClipStore()

    private let defaults: UserDefaults?
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let lock = NSLock()

    private(set) var history: [ClipItem] = []
    private(set) var favorites: [ClipItem] = []

    private init() {
        defaults = UserDefaults(suiteName: AppGroupResolver.resolvedID)
        reload()
    }

    // MARK: - Settings

    var autoCaptureEnabled: Bool {
        get { defaults?.bool(forKey: Constants.Key.autoCapture) ?? true }
        set {
            defaults?.set(newValue, forKey: Constants.Key.autoCapture)
            notify()
        }
    }

    /// 键盘把 hasFullAccess 状态写回，主 App 读取后显示配置进度。
    var keyboardHasFullAccess: Bool {
        get { defaults?.bool(forKey: Constants.Key.keyboardHasFullAccess) ?? false }
        set {
            defaults?.set(newValue, forKey: Constants.Key.keyboardHasFullAccess)
            notify()
        }
    }

    // MARK: - Load / Save

    func reload() {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults?.data(forKey: Constants.Key.clips),
              let stored = try? decoder.decode(StoredClips.self, from: data) else {
            history = []
            favorites = []
            return
        }
        history = stored.history
        favorites = stored.favorites
    }

    private func persist() {
        let stored = StoredClips(history: history, favorites: favorites)
        guard let data = try? encoder.encode(stored) else { return }
        defaults?.set(data, forKey: Constants.Key.clips)
    }

    private func notify() {
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .clipStoreDidChange, object: nil)
        }
    }

    // MARK: - Capture

    /// 在键盘激活时调用：读取系统剪贴板并存入历史。
    /// 采用文本内容去重，不依赖 changeCount（键盘进程中该计数未必与主 App 同步）。
    @discardableResult
    func captureFromPasteboard() -> Bool {
        guard autoCaptureEnabled else { return false }
        #if canImport(UIKit)
        guard let text = UIPasteboard.general.string else { return false }
        return addToHistory(text)
        #else
        return false
        #endif
    }

    @discardableResult
    func addToHistory(_ rawText: String) -> Bool {
        let text = Self.sanitized(rawText)
        guard Self.isValid(text) else { return false }

        lock.lock()
        if history.first?.text == text {
            lock.unlock()
            return false
        }
        let item = ClipItem(text: text)
        var items = history.filter { $0.text != text }
        items.insert(item, at: 0)
        history = Array(items.prefix(Constants.maxHistoryCount))
        persist()
        lock.unlock()
        notify()
        return true
    }

    // MARK: - History

    func deleteHistory(id: UUID) {
        lock.lock()
        history.removeAll { $0.id == id }
        persist()
        lock.unlock()
        notify()
    }

    func clearHistory() {
        lock.lock()
        history.removeAll()
        persist()
        lock.unlock()
        notify()
    }

    // MARK: - Favorites

    /// 按内容切换收藏状态，历史条目与收藏条目可以共用同一段文本。
    func toggleFavorite(text rawText: String) {
        let text = Self.sanitized(rawText)
        guard Self.isValid(text) else { return }

        lock.lock()
        if let idx = favorites.firstIndex(where: { $0.text == text }) {
            favorites.remove(at: idx)
        } else {
            favorites.insert(ClipItem(text: text, isFavorite: true), at: 0)
        }
        persist()
        lock.unlock()
        notify()
    }

    func isFavorite(text: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return favorites.contains { $0.text == text }
    }

    func updateFavorite(id: UUID, text rawText: String) {
        let text = Self.sanitized(rawText)
        guard Self.isValid(text) else { return }

        lock.lock()
        if let idx = favorites.firstIndex(where: { $0.id == id }) {
            favorites[idx] = ClipItem(id: id, text: text, isFavorite: true)
            persist()
        }
        lock.unlock()
        notify()
    }

    func deleteFavorite(id: UUID) {
        lock.lock()
        favorites.removeAll { $0.id == id }
        persist()
        lock.unlock()
        notify()
    }

    // MARK: - Helpers

    static func sanitized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isValid(_ text: String) -> Bool {
        guard !text.isEmpty, text.count <= Constants.maxTextLength else { return false }
        // 4–8 位纯数字多半是验证码，不记录，避免误存敏感信息。
        let looksLikeCode = text.count >= 4 && text.count <= 8 && text.allSatisfy { $0.isNumber }
        return !looksLikeCode
    }
}
