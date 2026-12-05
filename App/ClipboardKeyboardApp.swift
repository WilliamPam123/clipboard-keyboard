import SwiftUI
import UIKit

@main
struct ClipboardKeyboardApp: App {
    @State private var showOnboarding = !UserDefaults.standard.bool(
        forKey: Constants.Key.onboardingDone
    )

    var body: some Scene {
        WindowGroup {
            ContentView()
                .sheet(isPresented: $showOnboarding) {
                    OnboardingView {
                        showOnboarding = false
                    }
                }
                .onReceive(
                    NotificationCenter.default.publisher(for: .showOnboarding)
                ) { _ in
                    showOnboarding = true
                }
                .onReceive(
                    NotificationCenter.default.publisher(
                        for: UIApplication.didBecomeActiveNotification
                    )
                ) { _ in
                    ClipStore.shared.reload()
                }
        }
    }
}
