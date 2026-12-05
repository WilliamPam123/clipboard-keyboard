import Foundation

/// 侧载（Sideloadly / AltStore）重签 IPA 时，签名工具可能替换 App Group 标识，
/// 写死的 group ID 会失效。这里从签名描述文件里读取实际授予的 App Group，
/// 主 App 与键盘扩展各自读取，只要拿到同一个组就能共享数据。
enum AppGroupResolver {
    static let fallbackID = "group.com.clipboardhelper.app"

    static let resolvedID: String = {
        if let groups = groupsFromProvisioningProfile(), let first = groups.first {
            return first
        }
        // 描述文件里读不到时，逐个尝试候选，取系统能解析出容器的那个。
        for id in [fallbackID] where FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: id
        ) != nil {
            return id
        }
        return fallbackID
    }()

    /// 共享存储是否真正可用（可写可读）。用于设置页诊断。
    static var isSharedStorageAvailable: Bool {
        let defaults = UserDefaults(suiteName: resolvedID)
        let probeKey = "__clipboard_probe__"
        defaults?.set(true, forKey: probeKey)
        let ok = defaults?.bool(forKey: probeKey) == true
        defaults?.removeObject(forKey: probeKey)
        return ok
    }

    private static func groupsFromProvisioningProfile() -> [String]? {
        guard let url = Bundle.main.url(
            forResource: "embedded",
            withExtension: "mobileprovision"
        ),
        let data = try? Data(contentsOf: url),
        let text = String(data: data, encoding: .isoLatin1) else {
            return nil
        }

        let marker = "com.apple.security.application-groups"
        guard let markerRange = text.range(of: marker) else { return nil }

        var rest = String(text[markerRange.upperBound...])
        guard let arrayStart = rest.range(of: "<array>") else { return nil }
        rest = String(rest[arrayStart.upperBound...])
        guard let arrayEnd = rest.range(of: "</array>") else { return nil }
        let arrayBody = String(rest[..<arrayEnd.lowerBound])

        var result: [String] = []
        var cursor = arrayBody
        while let start = cursor.range(of: "<string>"),
              let end = cursor.range(of: "</string>"),
              start.lowerBound < end.lowerBound {
            result.append(String(cursor[start.upperBound..<end.lowerBound]))
            cursor = String(cursor[end.upperBound...])
        }
        return result.isEmpty ? nil : result
    }
}
