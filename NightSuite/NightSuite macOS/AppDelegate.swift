import Cocoa

/// 主 App 仅作为两个 Safari Extension 的容器。
/// 扩展在 Safari「设置 → 扩展」中启用；本窗口展示包含的扩展与启用指引，
/// 并提供一键跳转到 Safari 扩展设置的入口。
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
        window.makeKeyAndOrderFront(nil)
        self.window = window
    }

    private func makeContentViewController() -> NSViewController {
        let vc = NSViewController()
        let view = NSView()
        view.autoresizingMask = [.width, .height]
        vc.view = view

        let titleLabel = NSTextField(labelWithString: "NightSuite · 夜间模式双扩展")
        titleLabel.font = NSFont.boldSystemFont(ofSize: 18)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let body = NSTextField(wrappingLabelWithString:
            "本 App 内含两个独立的 Safari 扩展，可按需分别启用：\n\n" +
            "• Dark Invert —— 整页反色，图片/视频二次反色，可调亮度、对比度与反色强度，支持站点白名单。\n" +
            "• Warm Night —— 暖色夜览，叠加暖黄/琥珀滤镜，可按时间段自动切换冷暖，可调暖色强度、亮度与蒙层。\n\n" +
            "启用方式：打开 Safari → 设置 → 扩展，勾选需要的扩展并在弹出的授权中允许。"
        )
        body.font = NSFont.systemFont(ofSize: 13)
        body.textColor = .secondaryLabelColor
        body.translatesAutoresizingMaskIntoConstraints = false

        let openSettingsButton = NSButton(title: "打开 Safari 扩展设置", target: self,
                                          action: #selector(openSafariExtensionSettings(_:)))
        openSettingsButton.bezelStyle = .rounded
        openSettingsButton.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(titleLabel)
        view.addSubview(body)
        view.addSubview(openSettingsButton)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),

            body.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            body.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            body.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),

            openSettingsButton.topAnchor.constraint(equalTo: body.bottomAnchor, constant: 24),
            openSettingsButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            openSettingsButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -24),
        ])

        return vc
    }

    @objc private func openSafariExtensionSettings(_ sender: NSButton) {
        // 通过 Apple 系统 URL 直达 Safari 设置的扩展页
        if let url = URL(string: "x-apple.systempreferences:com.apple.Safari-Settings.extensions") {
            NSWorkspace.shared.open(url)
        }
    }
}
