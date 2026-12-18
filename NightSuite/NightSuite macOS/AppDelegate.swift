import Cocoa

/// 主 App 仅作为两个 Safari Extension 的容器。
/// 本窗口负责：清晰分步指引、直达 Safari 扩展设置、说明工具栏图标的显示方式。
class AppDelegate: NSObject, NSApplicationDelegate {

    var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildWindow()
    }

    private func buildWindow() {
        let content = makeContentViewController()
        let window = NSWindow(contentViewController: content)
        window.title = "NightSuite"
        window.styleMask = [.titled, .closable, .resizable]
        window.center()
        window.setContentSize(NSSize(width: 520, height: 560))
        window.minSize = NSSize(width: 460, height: 480)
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

        let content = NSView()
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.documentView = content

        // MARK: 标题
        let titleLabel = NSTextField(labelWithString: "NightSuite · 夜间模式双扩展")
        titleLabel.font = NSFont.boldSystemFont(ofSize: 18)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(titleLabel)

        let subtitle = NSTextField(wrappingLabelWithString:
            "本 App 内含两个独立的 Safari 扩展，可分别启用：\n" +
            "• Dark Invert —— 整页反色，图片/视频二次反色，可调亮度、对比度与反色强度。\n" +
            "• Warm Night —— 暖色夜览，叠加暖黄/琥珀滤镜，可按时间段自动切换冷暖。"
        )
        subtitle.font = NSFont.systemFont(ofSize: 13)
        subtitle.textColor = .secondaryLabelColor
        subtitle.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(subtitle)

        // MARK: 分步指引
        let stepsTitle = NSTextField(labelWithString: "启用步骤")
        stepsTitle.font = NSFont.boldSystemFont(ofSize: 14)
        stepsTitle.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stepsTitle)

        let steps = NSTextField(wrappingLabelWithString:
            "1. 点击下方「打开 Safari 扩展设置」，Safari 会自动打开扩展管理页。\n" +
            "2. 在左侧列表找到 Dark Invert / Warm Night，勾选前面的方框启用。\n" +
            "3. 若弹出授权提示，选择「允许」。\n" +
            "4. 回到 Safari，看地址栏右侧工具栏：点击扩展图标即可调整参数。"
        )
        steps.font = NSFont.systemFont(ofSize: 13)
        steps.lineBreakMode = .byWordWrapping
        steps.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(steps)

        // MARK: 工具栏图标找不到的提示
        let tipBox = NSBox()
        tipBox.boxType = .custom
        tipBox.fillColor = NSColor.controlBackgroundColor
        tipBox.cornerRadius = 10
        tipBox.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(tipBox)

        let tipTitle = NSTextField(labelWithString: "看不到扩展图标？")
        tipTitle.font = NSFont.boldSystemFont(ofSize: 12)
        tipTitle.translatesAutoresizingMaskIntoConstraints = false
        tipBox.contentView?.addSubview(tipTitle)

        let tipBody = NSTextField(wrappingLabelWithString:
            "Safari 默认可能把扩展图标收进工具栏溢出菜单：\n" +
            "• 点击地址栏右侧的「⊟ / 拼图」图标，在弹出列表里即可看到两个扩展。\n" +
            "• 或在 Safari 菜单栏选择「显示 → 自定工具栏」，把图标拖到工具栏上。"
        )
        tipBody.font = NSFont.systemFont(ofSize: 12)
        tipBody.textColor = .secondaryLabelColor
        tipBody.translatesAutoresizingMaskIntoConstraints = false
        tipBox.contentView?.addSubview(tipBody)

        // MARK: 按钮
        let openSettingsButton = NSButton(title: "打开 Safari 扩展设置", target: self,
                                          action: #selector(openSafariExtensionSettings(_:)))
        openSettingsButton.bezelStyle = .rounded
        openSettingsButton.keyEquivalent = "\r"
        openSettingsButton.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(openSettingsButton)

        let openSafariButton = NSButton(title: "打开 Safari", target: self,
                                         action: #selector(openSafariApp(_:)))
        openSafariButton.bezelStyle = .rounded
        openSafariButton.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(openSafariButton)

        let footer = NSTextField(wrappingLabelWithString:
            "提示：每个扩展的开关、强度与白名单都在其弹窗内调整；改动即时生效，无需重启 Safari。"
        )
        footer.font = NSFont.systemFont(ofSize: 11)
        footer.textColor = .tertiaryLabelColor
        footer.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(footer)

        let pad: CGFloat = 28
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: content.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            titleLabel.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),

            subtitle.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            subtitle.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            subtitle.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),

            stepsTitle.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 22),
            stepsTitle.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),

            steps.topAnchor.constraint(equalTo: stepsTitle.bottomAnchor, constant: 8),
            steps.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            steps.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),

            tipBox.topAnchor.constraint(equalTo: steps.bottomAnchor, constant: 18),
            tipBox.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            tipBox.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),

            tipTitle.topAnchor.constraint(equalTo: tipBox.contentView!.topAnchor, constant: 12),
            tipTitle.leadingAnchor.constraint(equalTo: tipBox.contentView!.leadingAnchor, constant: 14),
            tipBody.topAnchor.constraint(equalTo: tipTitle.bottomAnchor, constant: 6),
            tipBody.leadingAnchor.constraint(equalTo: tipBox.contentView!.leadingAnchor, constant: 14),
            tipBody.trailingAnchor.constraint(equalTo: tipBox.contentView!.trailingAnchor, constant: -14),
            tipBody.bottomAnchor.constraint(equalTo: tipBox.contentView!.bottomAnchor, constant: -12),

            openSettingsButton.topAnchor.constraint(equalTo: tipBox.bottomAnchor, constant: 22),
            openSettingsButton.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            openSafariButton.leadingAnchor.constraint(equalTo: openSettingsButton.trailingAnchor, constant: 10),
            openSafariButton.centerYAnchor.constraint(equalTo: openSettingsButton.centerYAnchor),

            footer.topAnchor.constraint(equalTo: openSettingsButton.bottomAnchor, constant: 16),
            footer.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            footer.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),
            footer.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -20),
        ])

        return vc
    }

    @objc private func openSafariExtensionSettings(_ sender: NSButton) {
        // 通过 Apple 系统 URL 直达 Safari 设置的扩展页
        if let url = URL(string: "x-apple.systempreferences:com.apple.Safari-Settings.extensions") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func openSafariApp(_ sender: NSButton) {
        // 直接拉起 Safari 主程序
        let safariUrl = URL(fileURLWithPath: "/Applications/Safari.app")
        if FileManager.default.fileExists(atPath: safariUrl.path) {
            NSWorkspace.shared.openApplication(at: safariUrl, configuration: NSWorkspace.OpenConfiguration())
        }
    }
}
