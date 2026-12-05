import SwiftUI
import UIKit

struct SettingsView: View {
    @State private var autoCapture = ClipStore.shared.autoCaptureEnabled
    @State private var fullAccess = ClipStore.shared.keyboardHasFullAccess

    var body: some View {
        NavigationStack {
            Form {
                Section("键盘状态") {
                    HStack {
                        Label(
                            "完全访问",
                            systemImage: fullAccess ? "checkmark.circle.fill" : "xmark.circle"
                        )
                        Spacer()
                        Text(fullAccess ? "已开启" : "未开启")
                            .foregroundStyle(fullAccess ? .green : .orange)
                    }
                    if !fullAccess {
                        Text("前往 设置 > 通用 > 键盘 > 键盘 > 剪贴板，打开「允许完全访问」。打开后回到本 App，状态会自动更新。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Button("打开系统键盘设置") {
                        guard let url = URL(string: UIApplication.openSettingsURLString) else {
                            return
                        }
                        UIApplication.shared.open(url)
                    }
                }

                Section("自动捕获") {
                    Toggle("唤起键盘时读取剪贴板", isOn: $autoCapture)
                        .onChange(of: autoCapture) { _, newValue in
                            ClipStore.shared.autoCaptureEnabled = newValue
                        }
                    Text("关闭后键盘只显示已保存的内容，不会读取系统剪贴板。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("数据") {
                    Text("最近记录最多保留 10 条，收藏数量不限。所有内容仅保存在本机，不会上传。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack {
                        Label(
                            "键盘共享存储",
                            systemImage: AppGroupResolver.isSharedStorageAvailable
                                ? "checkmark.circle.fill" : "xmark.circle"
                        )
                        Spacer()
                        Text(AppGroupResolver.isSharedStorageAvailable ? "正常" : "异常")
                            .foregroundStyle(
                                AppGroupResolver.isSharedStorageAvailable ? .green : .red
                            )
                    }
                    if !AppGroupResolver.isSharedStorageAvailable {
                        Text("侧载签名工具可能剥离了 App Group 权限。请用 Sideloadly 重新签名安装，且不要勾选「移除扩展」。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button("重新查看使用引导") {
                        UserDefaults.standard.set(
                            false,
                            forKey: Constants.Key.onboardingDone
                        )
                        NotificationCenter.default.post(name: .showOnboarding, object: nil)
                    }
                }
            }
            .navigationTitle("设置")
            .clipRefresh {
                ClipStore.shared.reload()
                autoCapture = ClipStore.shared.autoCaptureEnabled
                fullAccess = ClipStore.shared.keyboardHasFullAccess
            }
        }
    }
}
