import SwiftUI

struct OnboardingView: View {
    let onDone: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("剪贴板键盘")
                            .font(.largeTitle.bold())
                        Text("三步配置，之后在任何输入框都能一键粘贴历史内容。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    StepCard(
                        number: 1,
                        title: "添加键盘",
                        detail: "打开 设置 > 通用 > 键盘 > 键盘 > 添加新键盘，在第三方键盘里选择「剪贴板」。"
                    )
                    StepCard(
                        number: 2,
                        title: "开启完全访问",
                        detail: "点击已添加的「剪贴板」，打开「允许完全访问」。否则键盘无法读取系统剪贴板，也读不到已保存的内容。"
                    )
                    StepCard(
                        number: 3,
                        title: "开始使用",
                        detail: "在任意输入框长按地球键切换到「剪贴板」键盘。复制的文字会在唤起键盘时自动记录，点按条目即可直接插入。若弹出「允许粘贴」请选择允许。"
                    )

                    Button("我知道了") {
                        onDone()
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            UserDefaults.standard.set(
                true,
                forKey: Constants.Key.onboardingDone
            )
        }
    }
}

private struct StepCard: View {
    let number: Int
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Color.accentColor, in: Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
