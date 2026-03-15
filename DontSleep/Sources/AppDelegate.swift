import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let sleepManager = SleepManager()
    private let launchAtLoginManager = LaunchAtLoginManager()

    // SF Symbol names for menu bar icon
    private let iconSleepAllowed = "moon.zzz"
    private let iconSleepPrevented = "cup.and.saucer.fill"

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon — this is a menu bar-only app
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateIcon()
        buildMenu()
    }

    // MARK: - Menu

    private func buildMenu() {
        let menu = NSMenu()

        let toggleItem = NSMenuItem(
            title: "Prevent Sleep",
            action: #selector(toggleSleep),
            keyEquivalent: "s"
        )
        toggleItem.target = self
        menu.addItem(toggleItem)

        menu.addItem(NSMenuItem.separator())

        // Status display
        let statusItem = NSMenuItem(title: statusText(), action: nil, keyEquivalent: "")
        statusItem.isEnabled = false
        statusItem.tag = 100 // tag for easy lookup
        menu.addItem(statusItem)

        menu.addItem(NSMenuItem.separator())

        let launchItem = NSMenuItem(
            title: "Launch at Login",
            action: #selector(toggleLaunchAtLogin),
            keyEquivalent: ""
        )
        launchItem.target = self
        launchItem.tag = 200
        launchItem.state = launchAtLoginManager.isEnabled ? .on : .off
        menu.addItem(launchItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(
            title: "Quit DontSleep",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        menu.addItem(quitItem)

        self.statusItem.menu = menu
    }

    // MARK: - Actions

    @objc private func toggleLaunchAtLogin() {
        launchAtLoginManager.toggle()
        if let item = statusItem.menu?.item(withTag: 200) {
            item.state = launchAtLoginManager.isEnabled ? .on : .off
        }
    }

    @objc private func toggleSleep() {
        sleepManager.toggle()
        updateIcon()
        updateMenu()
    }

    // MARK: - UI Updates

    private func updateIcon() {
        guard let button = statusItem.button else { return }

        let symbolName = sleepManager.isPreventingSleep ? iconSleepPrevented : iconSleepAllowed

        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "DontSleep") {
            image.isTemplate = true // adapts to light/dark menu bar
            button.image = image
        } else {
            // Fallback for older macOS
            button.title = sleepManager.isPreventingSleep ? "☕" : "💤"
        }
    }

    private func updateMenu() {
        guard let menu = statusItem.menu else { return }

        // Update toggle item title
        if let toggleItem = menu.items.first {
            toggleItem.title = sleepManager.isPreventingSleep ? "Allow Sleep" : "Prevent Sleep"
        }

        // Update status text
        if let statusItem = menu.item(withTag: 100) {
            statusItem.title = statusText()
        }
    }

    private func statusText() -> String {
        sleepManager.isPreventingSleep
            ? "✓ Sleep is prevented"
            : "Sleep is allowed"
    }
}
