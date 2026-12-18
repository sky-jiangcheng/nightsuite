import Cocoa

/// 主 App 仅作为两个 Safari Extension 的容器。
/// 视觉方向：冷感、克制、分层、正式，服务于「减弱屏幕光、护眼」。
class AppDelegate: NSObject, NSApplicationDelegate {

    var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildWindow()
    }

    // 冷色板（深色下由系统语义色提供正确对比，不写死深色文字）
    private let accent = NSColor(red: 0.30, green: 0.53, blue: 0.76, alpha: 1)
    private var cardBg: NSColor {
        switch NSApp.effectiveAppearance.name {
        case .darkAqua, .vibrantDark:
            return NSColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1)
        default:
            return NSColor(red: 0.984, green: 0.988, blue: 0.992, alpha: 1)
        }
    }
    private var cardBorder: NSColor { .separatorColor }
    private var titleColor: NSColor { .labelColor }
    private var bodyColor: NSColor { .secondaryLabelColor }
    private var faintColor: NSColor { .tertiaryLabelColor }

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
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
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

        // MARK: 按钮行（两个等宽撑满，居中对齐，不再偏左）
        let buttonRow = NSStackView()
        buttonRow.orientation = .horizontal
        buttonRow.spacing = 12
        buttonRow.alignment = .centerY
        buttonRow.distribution = .fillEqually
        buttonRow.translatesAutoresizingMaskIntoConstraints = false

        let openSettingsButton = makeActionButton(title: "打开 Safari 扩展设置", primary: true)
        openSettingsButton.target = self
        openSettingsButton.action = #selector(openSafariExtensionSettings(_:))
        openSettingsButton.keyEquivalent = "\r"

        let openSafariButton = makeActionButton(title: "打开 Safari", primary: false)
        openSafariButton.target = self
        openSafariButton.action = #selector(openSafariApp(_:))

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

            buttonRow.topAnchor.constraint(equalTo: stepsCard.bottomAnchor, constant: 14),
            buttonRow.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: pad),
            buttonRow.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -pad),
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

        // 钻石切面品牌标识（原生绘制，多分辨率锐利）
        let logoView = DiamondMarkView()
        logoView.translatesAutoresizingMaskIntoConstraints = false
        logoView.setContentHuggingPriority(.required, for: .horizontal)
        logoView.setContentHuggingPriority(.required, for: .vertical)

        let title = NSTextField(labelWithString: "NightSuite")
        title.font = NSFont.boldSystemFont(ofSize: 25)
        title.textColor = titleColor
        title.alignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false

        let subtitle = NSTextField(wrappingLabelWithString: "夜间模式双扩展 · 反色护眼 + 柔和暖光，克制屏幕光线")
        subtitle.font = NSFont.systemFont(ofSize: 13)
        subtitle.textColor = bodyColor
        subtitle.alignment = .center
        subtitle.translatesAutoresizingMaskIntoConstraints = false

        let textStack = NSStackView()
        textStack.orientation = .vertical
        textStack.alignment = .centerX
        textStack.spacing = 5
        textStack.translatesAutoresizingMaskIntoConstraints = false
        textStack.addArrangedSubview(title)
        textStack.addArrangedSubview(subtitle)

        let column = NSStackView()
        column.orientation = .vertical
        column.alignment = .centerX
        column.spacing = 18
        column.translatesAutoresizingMaskIntoConstraints = false
        column.addArrangedSubview(logoView)
        column.addArrangedSubview(textStack)

        box.addSubview(column)

        NSLayoutConstraint.activate([
            column.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            column.topAnchor.constraint(equalTo: box.topAnchor),
            column.bottomAnchor.constraint(equalTo: box.bottomAnchor),

            logoView.widthAnchor.constraint(equalToConstant: 72),
            logoView.heightAnchor.constraint(equalToConstant: 72),
            subtitle.widthAnchor.constraint(equalToConstant: 380)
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

    // 主按钮：系统强调色实心；次按钮：描边浅底
    private func makeActionButton(title: String, primary: Bool) -> NSButton {
        let button = NSButton(title: title, target: nil, action: nil)
        button.bezelStyle = .rounded
        button.font = NSFont.systemFont(ofSize: 13.5, weight: .semibold)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(equalToConstant: 38).isActive = true
        button.isBordered = true
        if primary {
            button.bezelColor = .controlAccentColor
            button.contentTintColor = .white
        } else {
            button.contentTintColor = titleColor
        }
        return button
    }

    private func makeNumberBadge(_ num: String) -> NSView {        let badge = NSView()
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

/// 刻面钻石多边形品牌标识：顶部三角台面 + 底部尖端，分冷蓝 / 暖金切面，中央嵌弯月与星点。
/// 全部用贝塞尔路径在后台 @2x 画布绘制，多分辨率锐利、不依赖位图资源。
final class DiamondMarkView: NSView {

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = .clear
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
        layer?.backgroundColor = .clear
    }

    override var intrinsicContentSize: NSSize { NSSize(width: 72, height: 72) }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let box = bounds
        let pad: CGFloat = 12
        let f = NSRect(x: pad, y: pad, width: box.width - pad * 2, height: box.height - pad * 2)

        // 外形轮廓：顶部宽台面，向下收束成尖端（标准钻石刻面比例）
        let topL = NSPoint(x: f.minX + f.width * 0.14, y: f.maxY)
        let topR = NSPoint(x: f.maxX - f.width * 0.14, y: f.maxY)
        let girdleL = NSPoint(x: f.minX, y: f.minY + f.height * 0.52)
        let girdleR = NSPoint(x: f.maxX, y: f.minY + f.height * 0.52)
        let tip = NSPoint(x: f.midX, y: f.minY)
        let midL = NSPoint(x: f.minX + f.width * 0.20, y: f.minY + f.height * 0.26)
        let midR = NSPoint(x: f.maxX - f.width * 0.20, y: f.minY + f.height * 0.26)

        // 切面颜色：冷钢蓝为主，右下一抹暖金呼应暖光
        let facetDark = NSColor(red: 0.16, green: 0.24, blue: 0.36, alpha: 1)
        let facetMid  = NSColor(red: 0.30, green: 0.44, blue: 0.60, alpha: 1)
        let facetLight = NSColor(red: 0.52, green: 0.66, blue: 0.80, alpha: 1)
        let facetGold = NSColor(red: 0.80, green: 0.64, blue: 0.34, alpha: 1)
        let facetGoldD = NSColor(red: 0.62, green: 0.48, blue: 0.26, alpha: 1)

        // 上半部（台面冠部）：左、中、右三块切面
        drawTriangle(ctx, a: topL, b: topR, c: girdleL, fill: facetDark)
        drawTriangle(ctx, a: topR, b: girdleR, c: girdleL, fill: facetMid)
        drawTriangle(ctx, a: topL, b: girdleL, c: girdleR, fill: facetLight)

        // 下半部（亭部）：从腰棱到尖端的刻面
        drawTriangle(ctx, a: girdleL, b: midL, c: tip, fill: facetDark)
        drawQuad(ctx, a: girdleL, b: girdleR, c: midR, d: midL, fill: facetMid)
        drawTriangle(ctx, a: girdleR, b: midR, c: tip, fill: facetGold)
        drawTriangle(ctx, a: midL, b: tip, c: midR, fill: facetGoldD)

        // 轮廓描边：细线冷光
        let outline = NSBezierPath()
        outline.move(to: topL)
        outline.line(to: topR)
        outline.line(to: girdleR)
        outline.line(to: tip)
        outline.line(to: girdleL)
        outline.close()
        facetLight.withAlphaComponent(0.55).setStroke()
        outline.lineWidth = 1.2
        outline.stroke()

        // 右上角弯月（夜间意象，点缀在轮廓外上方留白处，不压切面）
        let moonR = f.width * 0.11
        let moonCx = f.maxX - f.width * 0.16
        let moonCy = f.minY + f.height * 0.90
        let moon = NSBezierPath()
        moon.appendArc(withCenter: NSPoint(x: moonCx, y: moonCy), radius: moonR,
                       startAngle: 50, endAngle: 310, clockwise: false)
        let inner = NSBezierPath()
        inner.appendArc(withCenter: NSPoint(x: moonCx + moonR * 0.30, y: moonCy + moonR * 0.12),
                        radius: moonR * 0.76, startAngle: 310, endAngle: 50, clockwise: true)
        moon.append(inner)
        moon.close()
        NSColor(red: 0.95, green: 0.97, blue: 1.0, alpha: 0.96).setFill()
        moon.fill()

        // 左上星点
        let star = NSBezierPath()
        let starP = NSPoint(x: f.minX + f.width * 0.16, y: f.minY + f.height * 0.86)
        star.appendArc(withCenter: starP, radius: f.width * 0.032, startAngle: 0, endAngle: 360, clockwise: true)
        NSColor(red: 1.0, green: 0.90, blue: 0.62, alpha: 0.95).setFill()
        star.fill()
    }

    private func drawTriangle(_ ctx: CGContext, a: NSPoint, b: NSPoint, c: NSPoint, fill: NSColor) {
        let p = NSBezierPath()
        p.move(to: a); p.line(to: b); p.line(to: c); p.close()
        fill.setFill(); p.fill()
    }

    private func drawQuad(_ ctx: CGContext, a: NSPoint, b: NSPoint, c: NSPoint, d: NSPoint, fill: NSColor) {
        let p = NSBezierPath()
        p.move(to: a); p.line(to: b); p.line(to: c); p.line(to: d); p.close()
        fill.setFill(); p.fill()
    }
}
