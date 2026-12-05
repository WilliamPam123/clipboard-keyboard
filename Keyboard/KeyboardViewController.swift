import UIKit

final class KeyboardViewController: UIInputViewController {

    private var keyboardView: KeyboardView?

    override func viewDidLoad() {
        super.viewDidLoad()

        let view = KeyboardView(controller: self)
        view.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(view)
        self.keyboardView = view

        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: self.view.topAnchor),
            view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            view.heightAnchor.constraint(equalToConstant: 320),
            self.view.heightAnchor.constraint(equalToConstant: 320)
        ])

        view.setKeyboardSwitchVisible(needsInputModeSwitchKey)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ClipStore.shared.reload()
        ClipStore.shared.captureFromPasteboard()
        keyboardView?.refresh()

        if ClipStore.shared.keyboardHasFullAccess != hasFullAccess {
            ClipStore.shared.keyboardHasFullAccess = hasFullAccess
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        keyboardView?.setKeyboardSwitchVisible(needsInputModeSwitchKey)
    }

    func insertText(_ text: String) {
        textDocumentProxy.insertText(text)
        let feedback = UIImpactFeedbackGenerator(style: .light)
        feedback.impactOccurred()
    }
}
