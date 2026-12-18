import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 主 App 仅作为两个 Safari Extension 的容器；扩展在 Safari 设置 → 扩展 中启用。
    }
}
