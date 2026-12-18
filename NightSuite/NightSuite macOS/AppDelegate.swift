import Cocoa

/// 主 App 仅作为两个 Safari Extension 的容器。
/// 视觉方向：冷感、克制、分层、正式，服务于「减弱屏幕光、护眼」。
class AppDelegate: NSObject, NSApplicationDelegate {

    var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildWindow()
    }

    // 冷色板
    private let accent = NSColor(red: 0.239, green: 0.384, blue: 0.518, alpha: 1)
    private let cardBg = NSColor(red: 0.984, green: 0.988, blue: 0.992, alpha: 1)
    private let cardBorder = NSColor(red: 0.886, green: 0.910, blue: 0.933, alpha: 1)
    private var titleColor: NSColor { effectiveTitleColor() }
    private var bodyColor: NSColor { effectiveBodyColor() }
    private let faintColor = NSColor(red: 0.545, green: 0.588, blue: 0.647, alpha: 1)

    private func effectiveTitleColor() -> NSColor {
        switch NSApp.effectiveAppearance.name {
        case .darkAqua, .vibrantDark:
            return NSColor(red: 0.906, green: 0.933, blue: 0.957, alpha: 1)
        default:
            return NSColor(red: 0.110, green: 0.141, blue: 0.188, alpha: 1)
        }
    }

    private func effectiveBodyColor() -> NSColor {
        switch NSApp.effectiveAppearance.name {
        case .darkAqua, .vibrantDark:
            return NSColor(red: 0.690, green: 0.733, blue: 0.776, alpha: 1)
        default:
            return NSColor(red: 0.357, green: 0.400, blue: 0.459, alpha: 1)
        }
    }

    private func buildWindow() {
        let vc = makeContentViewController()
        let window = NSWindow(contentViewController: vc)
        window.title = "NightSuite"
        window.styleMask = [.titled, .closable, .resizable]
        window.center()
        window.setContentSize(NSSize(width: 560, height: 640))
        window.minSize = NSSize(width: 500, height: 560)
        window.makeKeyAndOrderFront(nil)
        self.window = window
    }

    private func makeContentViewController() -> NSViewController {
        let vc = NSViewController()
        let view = NSView()
        view.autoresizingMask = [.width, .height]
        vc.view = view

        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.autoresizingMask = [.width, .height]
        view.addSubview(scroll)

        let content = NSStackView()
        content.orientation = .vertical
        content.alignment = .width
        content.spacing = 16
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.documentView = content

        // MARK: 头部（细线分隔，无大色块）
        let header = makeHeader()
        content.addArrangedSubview(header)

        // MARK: 双扩展卡片
        let darkCard = makeExtCard(
            badge: "🌙",
            title: "Dark Invert",
            desc: "整页反色，图片 / 视频二次反色；可调亮度、对比度与反色强度，压低屏幕亮度。"
        )
        let warmCard = makeExtCard(
            badge: "🌅",
            title: "Warm Night",
            desc: "柔和暖光滤镜，降低刺眼反光；可按时间段自动切换冷暖。"
        )
        content.addArrangedSubview(darkCard)
        content.addArrangedSubview(warmCard)

        // MARK: 步骤卡片
        let stepsCard = makeStepsCard()
        content.addArrangedSubview(stepsCard)

        // MARK: 按钮行
        let buttonRow = NSStackView()
        buttonRow.orientation = .horizontal
        buttonRow.spacing = 12
        buttonRow.alignment = .centerY
        buttonRow.translatesAutoresizingMaskIntoConstraints = false

        let openSettingsButton = NSButton(title: "打开 Safari 扩展设置", target: self,
                                          action: #selector(openSafariExtensionSettings(_:)))
        openSettingsButton.bezelStyle = .rounded
        openSettingsButton.keyEquivalent = "\r"
        openSettingsButton.font = NSFont.systemFont(ofSize: 14, weight: .semibold)

        let openSafariButton = NSButton(title: "打开 Safari", target: self,
                                         action: #selector(openSafariApp(_:)))
        openSafariButton.bezelStyle = .rounded
        buttonRow.addArrangedSubview(openSettingsButton)
        buttonRow.addArrangedSubview(openSafariButton)
        content.addArrangedSubview(buttonRow)

        let footer = NSTextField(wrappingLabelWithString:
            "每个扩展的开关、强度与白名单都在其弹窗内调整；改动即时生效，无需重启 Safari。"
        )
        footer.font = NSFont.systemFont(ofSize: 11)
        footer.textColor = faintColor
        footer.alignment = .center
        footer.isBezeled = false
        footer.drawsBackground = false
        content.addArrangedSubview(footer)

        let pad: CGFloat = 28
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            content.topAnchor.constraint(equalTo: scroll.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            content.widthAnchor.constraint(equalTo: scroll.widthAnchor),

            header.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: content.trailingAnchor),

            darkCard.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            darkCard.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),
            warmCard.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            warmCard.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),
            stepsCard.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            stepsCard.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),

            buttonRow.topAnchor.constraint(equalTo: stepsCard.bottomAnchor, constant: 6),
            footer.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            footer.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),
            footer.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16)
        ])

        return vc
    }

    // MARK: - 子视图构造

    private func makeHeader() -> NSView {
        let box = NSView()
        box.translatesAutoresizingMaskIntoConstraints = false

        let badge = NSView()
        badge.wantsLayer = true
        badge.layer?.backgroundColor = cardBg.cgColor
        badge.layer?.borderColor = cardBorder.cgColor
        badge.layer?.borderWidth = 1
        badge.layer?.cornerRadius = 12
        badge.translatesAutoresizingMaskIntoConstraints = false

        let badgeGlyph = NSTextField(labelWithString: "🌙")
        badgeGlyph.font = NSFont.systemFont(ofSize: 22)
        badgeGlyph.translatesAutoresizingMaskIntoConstraints = false
        badge.addSubview(badgeGlyph)

        let title = NSTextField(labelWithString: "NightSuite")
        title.font = NSFont.boldSystemFont(ofSize: 22)
        title.textColor = titleColor
        title.translatesAutoresizingMaskIntoConstraints = false

        let subtitle = NSTextField(wrappingLabelWithString: "夜间模式双扩展 · 反色护眼 + 柔和暖光，克制屏幕光线")
        subtitle.font = NSFont.systemFont(ofSize: 13)
        subtitle.textColor = bodyColor
        subtitle.translatesAutoresizingMaskIntoConstraints = false

        box.addSubview(badge)
        box.addSubview(title)
        box.addSubview(subtitle)

        NSLayoutConstraint.activate([
            badge.leadingAnchor.constraint(equalTo: box.leadingAnchor),
            badge.centerYAnchor.constraint(equalTo: box.centerYAnchor),
            badge.widthAnchor.constraint(equalToConstant: 46),
            badge.heightAnchor.constraint(equalToConstant: 46),
            badgeGlyph.centerXAnchor.constraint(equalTo: badge.centerXAnchor),
            badgeGlyph.centerYAnchor.constraint(equalTo: badge.centerYAnchor),

            title.leadingAnchor.constraint(equalTo: badge.trailingAnchor, constant: 14),
            title.topAnchor.constraint(equalTo: box.topAnchor, constant: 6),
            subtitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 3),
            subtitle.trailingAnchor.constraint(equalTo: box.trailingAnchor),
            subtitle.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -6)
        ])
        return box
    }

    private func makeExtCard(badge: String, title: String, desc: String) -> NSView {
        let card = NSBox()
        card.boxType = .custom
        card.fillColor = cardBg
        card.borderColor = cardBorder
        card.borderWidth = 1
        card.cornerRadius = 14

        let badgeLabel = NSTextField(labelWithString: badge)
        badgeLabel.font = NSFont.systemFont(ofSize: 20)
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        card.contentView?.addSubview(badgeLabel)

        let titleLabel = NSTextField(labelWithString: title)
        titleLabel.font = NSFont.boldSystemFont(ofSize: 14)
        titleLabel.textColor = titleColor
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.contentView?.addSubview(titleLabel)

        let descLabel = NSTextField(wrappingLabelWithString: desc)
        descLabel.font = NSFont.systemFont(ofSize: 12.5)
        descLabel.textColor = bodyColor
        descLabel.translatesAutoresizingMaskIntoConstraints = false
        card.contentView?.addSubview(descLabel)

        NSLayoutConstraint.activate([
            badgeLabel.leadingAnchor.constraint(equalTo: card.contentView!.leadingAnchor, constant: 14),
            badgeLabel.centerYAnchor.constraint(equalTo: card.contentView!.centerYAnchor),
            badgeLabel.widthAnchor.constraint(equalToConstant: 32),

            titleLabel.leadingAnchor.constraint(equalTo: badgeLabel.trailingAnchor, constant: 10),
            titleLabel.topAnchor.constraint(equalTo: card.contentView!.topAnchor, constant: 13),
            descLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 3),
            descLabel.trailingAnchor.constraint(equalTo: card.contentView!.trailingAnchor, constant: -14),
            descLabel.widthAnchor.constraint(equalTo: card.contentView!.widthAnchor, constant: -56),
            descLabel.bottomAnchor.constraint(equalTo: card.contentView!.bottomAnchor, constant: -13)
        ])
        return card
    }

    private func makeStepsCard() -> NSView {
        let card = NSBox()
        card.boxType = .custom
        card.fillColor = cardBg
        card.borderColor = cardBorder
        card.borderWidth = 1
        card.cornerRadius = 14

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView?.addSubview(stack)

        let stepsTitle = NSTextField(labelWithString: "启用步骤")
        stepsTitle.font = NSFont.boldSystemFont(ofSize: 13)
        stepsTitle.textColor = titleColor
        stack.addArrangedSubview(stepsTitle)

        let steps: [(String, String)] = [
            ("1", "点击下方「打开 Safari 扩展设置」，Safari 会自动打开扩展管理页。"),
            ("2", "在左侧列表找到 Dark Invert / Warm Night，勾选前面的方框启用。"),
            ("3", "若弹出授权提示，选择「允许」。"),
            ("4", "回到 Safari，看地址栏右侧工具栏：点击扩展图标即可调整参数。")
        ]

        for (num, text) in steps {
            let row = NSStackView()
            row.orientation = .horizontal
            row.alignment = .centerY
            row.spacing = 10
            row.translatesAutoresizingMaskIntoConstraints = false

            let numBadge = makeNumberBadge(num)
            row.addArrangedSubview(numBadge)

            let textLabel = NSTextField(wrappingLabelWithString: text)
            textLabel.font = NSFont.systemFont(ofSize: 12.5)
            textLabel.textColor = bodyColor
            textLabel.lineBreakMode = .byWordWrapping
            textLabel.translatesAutoresizingMaskIntoConstraints = false
            row.addArrangedSubview(textLabel)
            textLabel.trailingAnchor.constraint(equalTo: row.trailingAnchor).isActive = true

            stack.addArrangedSubview(row)
        }

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.contentView!.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: card.contentView!.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: card.contentView!.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: card.contentView!.bottomAnchor, constant: -14)
        ])
        return card
    }

    private func makeNumberBadge(_ num: String) -> NSView {
        let badge = NSView()
        badge.wantsLayer = true
        badge.layer?.backgroundColor = accent.cgColor
        badge.layer?.cornerRadius = 10
        badge.translatesAutoresizingMaskIntoConstraints = false

        let label = NSTextField(labelWithString: num)
        label.font = NSFont.boldSystemFont(ofSize: 11)
        label.textColor = .white
        label.alignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        badge.addSubview(label)

        NSLayoutConstraint.activate([
            badge.widthAnchor.constraint(equalToConstant: 20),
            badge.heightAnchor.constraint(equalToConstant: 20),
            label.centerXAnchor.constraint(equalTo: badge.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: badge.centerYAnchor)
        ])
        return badge
    }

    @objc private func openSafariExtensionSettings(_ sender: NSButton) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Safari-Settings.extensions") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func openSafariApp(_ sender: NSButton) {
        let safariUrl = URL(fileURLWithPath: "/Applications/Safari.app")
        if FileManager.default.fileExists(atPath: safariUrl.path) {
            NSWorkspace.shared.openApplication(at: safariUrl, configuration: NSWorkspace.OpenConfiguration())
        }
    }
}
