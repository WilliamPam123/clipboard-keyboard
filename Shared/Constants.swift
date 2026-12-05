import Foundation

enum Constants {
    /// 签名后被实际授予的 App Group 由 AppGroupResolver 解析；这里只作为兜底值。

    enum Key {
        static let clips = "clips.v1"
        static let autoCapture = "autoCapture.v1"
        static let keyboardHasFullAccess = "keyboardHasFullAccess.v1"
        static let onboardingDone = "onboardingDone.v1"
    }

    static let maxHistoryCount = 10
    static let maxTextLength = 2000
}

extension Notification.Name {
    static let clipStoreDidChange = Notification.Name("clipStoreDidChange")
    static let showOnboarding = Notification.Name("showOnboarding")
}
