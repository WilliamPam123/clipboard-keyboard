import UIKit

final class KeyboardView: UIView, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    private enum Tab: Int {
        case recent
        case favorites
    }

    private weak var controller: KeyboardViewController?
    private var tab: Tab = .recent

    private let segmentedControl = UISegmentedControl(items: ["最近", "收藏"])
    private let globeButton = UIButton(type: .system)
    private let collectionView: UICollectionView
    private let emptyLabel = UILabel()

    init(controller: KeyboardViewController) {
        self.controller = controller
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 6
        layout.sectionInset = UIEdgeInsets(top: 6, left: 8, bottom: 6, right: 8)
        self.collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(frame: .zero)
        buildUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func buildUI() {
        backgroundColor = .systemBackground

        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(tabChanged), for: .valueChanged)

        globeButton.setImage(UIImage(systemName: "globe"), for: .normal)
        globeButton.tintColor = .label
        globeButton.accessibilityLabel = "切换键盘"
        globeButton.addTarget(
            controller,
            action: #selector(UIInputViewController.handleInputModeList(from:with:)),
            for: .allTouchEvents
        )
        globeButton.isHidden = true

        let toolbar = UIStackView(arrangedSubviews: [segmentedControl, globeButton])
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        toolbar.axis = .horizontal
        toolbar.spacing = 8

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.register(ClipCell.self, forCellWithReuseIdentifier: ClipCell.reuseID)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.alwaysBounceVertical = true

        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.font = .systemFont(ofSize: 13)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 2
        emptyLabel.isHidden = true

        addSubview(toolbar)
        addSubview(collectionView)
        addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            toolbar.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            toolbar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            toolbar.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),

            collectionView.topAnchor.constraint(equalTo: toolbar.bottomAnchor, constant: 6),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32)
        ])

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(storeDidChange),
            name: .clipStoreDidChange,
            object: nil
        )
    }

    func setKeyboardSwitchVisible(_ visible: Bool) {
        globeButton.isHidden = !visible
    }

    func refresh() {
        collectionView.reloadData()
        let isEmpty = currentItems.isEmpty
        emptyLabel.isHidden = !isEmpty
        if isEmpty {
            emptyLabel.text = tab == .recent
                ? "还没有复制记录\n复制一段文字后打开本键盘"
                : "还没有收藏\n点击条目右侧的星标添加"
        }
    }

    private var currentItems: [ClipItem] {
        tab == .recent ? ClipStore.shared.history : ClipStore.shared.favorites
    }

    @objc private func tabChanged() {
        tab = Tab(rawValue: segmentedControl.selectedSegmentIndex) ?? .recent
        refresh()
    }

    @objc private func storeDidChange() {
        refresh()
    }

    // MARK: - UICollectionViewDataSource

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        currentItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ClipCell.reuseID,
            for: indexPath
        ) as? ClipCell else {
            return UICollectionViewCell()
        }

        let item = currentItems[indexPath.item]
        cell.configure(text: item.text, isFavorite: ClipStore.shared.isFavorite(text: item.text))

        cell.onStar = { [weak self] in
            ClipStore.shared.toggleFavorite(text: item.text)
            self?.refresh()
        }
        cell.onDelete = { [weak self] in
            guard let self = self else { return }
            if self.tab == .recent {
                ClipStore.shared.deleteHistory(id: item.id)
            } else {
                ClipStore.shared.deleteFavorite(id: item.id)
            }
            self.refresh()
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = currentItems[indexPath.item]
        controller?.insertText(item.text)
        collectionView.deselectItem(at: indexPath, animated: false)
    }

    // MARK: - UICollectionViewDelegateFlowLayout

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: max(200, collectionView.bounds.width - 16), height: 52)
    }
}

// MARK: - ClipCell

final class ClipCell: UICollectionViewCell {
    static let reuseID = "ClipCell"

    var onStar: (() -> Void)?
    var onDelete: (() -> Void)?

    private let textLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.numberOfLines = 2
        label.textColor = .label
        return label
    }()

    private let starButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "star"), for: .normal)
        button.tintColor = .secondaryLabel
        return button
    }()

    private let deleteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "trash"), for: .normal)
        button.tintColor = .secondaryLabel
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.backgroundColor = .secondarySystemBackground
        contentView.layer.cornerRadius = 10
        contentView.layer.borderWidth = 0.5
        contentView.layer.borderColor = UIColor.separator.cgColor

        textLabel.translatesAutoresizingMaskIntoConstraints = false
        starButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(textLabel)
        contentView.addSubview(starButton)
        contentView.addSubview(deleteButton)

        NSLayoutConstraint.activate([
            textLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            textLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            textLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            textLabel.trailingAnchor.constraint(equalTo: starButton.leadingAnchor, constant: -4),

            starButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            starButton.trailingAnchor.constraint(equalTo: deleteButton.leadingAnchor, constant: -2),
            starButton.widthAnchor.constraint(equalToConstant: 32),
            starButton.heightAnchor.constraint(equalToConstant: 32),

            deleteButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            deleteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            deleteButton.widthAnchor.constraint(equalToConstant: 30),
            deleteButton.heightAnchor.constraint(equalToConstant: 32)
        ])

        starButton.addTarget(self, action: #selector(handleStar), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(handleDelete), for: .touchUpInside)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(text: String, isFavorite: Bool) {
        textLabel.text = text
        starButton.setImage(
            UIImage(systemName: isFavorite ? "star.fill" : "star"),
            for: .normal
        )
        starButton.tintColor = isFavorite ? .systemYellow : .secondaryLabel
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onStar = nil
        onDelete = nil
    }

    @objc private func handleStar() { onStar?() }
    @objc private func handleDelete() { onDelete?() }
}
