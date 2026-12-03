import Cocoa
import WebKit

// MARK: - Window kinds

enum WindowKind: String, CaseIterable {
    case ide
    case exploitFlow
    case mapTerminal

    var menuTitle: String {
        switch self {
        case .ide: return "IDE (Code Editor)"
        case .exploitFlow: return "Exploit-Flow"
        case .mapTerminal: return "Map + Terminal"
        }
    }

    var windowTitle: String {
        switch self {
        case .ide: return "AstraForge — exploit_chain.py"
        case .exploitFlow: return "AstraForge — Exploit Flow"
        case .mapTerminal: return "AstraForge — Network Map"
        }
    }

    var htmlFile: String {
        switch self {
        case .ide: return "index.html"
        case .exploitFlow: return "exploit-flow.html"
        case .mapTerminal: return "map-terminal.html"
        }
    }

    var autosaveName: String { "HackerTyper.\(rawValue)" }

    var defaultSize: NSSize {
        switch self {
        case .ide: return NSSize(width: 1280, height: 820)
        case .exploitFlow: return NSSize(width: 1180, height: 720)
        case .mapTerminal: return NSSize(width: 1100, height: 740)
        }
    }

    var minSize: NSSize {
        switch self {
        case .ide: return NSSize(width: 900, height: 560)
        case .exploitFlow: return NSSize(width: 800, height: 500)
        case .mapTerminal: return NSSize(width: 800, height: 520)
        }
    }
}

// MARK: - HTWindowController

final class HTWindowController: NSObject, WKScriptMessageHandler, WKNavigationDelegate, NSWindowDelegate {
    let kind: WindowKind
    let window: NSWindow
    let webView: WKWebView
    weak var app: AppDelegate?

    init(kind: WindowKind, app: AppDelegate) {
        self.kind = kind
        self.app = app

        let style: NSWindow.StyleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        let size = kind.defaultSize
        let win = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: style,
            backing: .buffered,
            defer: false
        )
        win.title = kind.windowTitle
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.isMovableByWindowBackground = true
        win.backgroundColor = NSColor(calibratedRed: 0.118, green: 0.118, blue: 0.118, alpha: 1)
        win.setFrameAutosaveName(kind.autosaveName)
        win.collectionBehavior = [.fullScreenPrimary]
        win.minSize = kind.minSize
        self.window = win

        let config = WKWebViewConfiguration()
        config.preferences.setValue(true, forKey: "developerExtrasEnabled")
        let wv = WKWebView(frame: NSRect(origin: .zero, size: size), configuration: config)
        wv.autoresizingMask = [.width, .height]
        wv.setValue(false, forKey: "drawsBackground")
        if #available(macOS 13.3, *) {
            wv.isInspectable = false
        }
        self.webView = wv

        super.init()

        wv.navigationDelegate = self
        win.delegate = self
        win.contentView = wv

        let ucc = wv.configuration.userContentController
        ucc.add(self, name: "ht")
        ucc.add(self, name: "quit")

        let resourceURL = Bundle.main.resourceURL!.appendingPathComponent(kind.htmlFile)
        wv.loadFileURL(resourceURL, allowingReadAccessTo: Bundle.main.resourceURL!)
    }

    func showCascaded(index: Int) {
        window.center()
        var f = window.frame
        f.origin.x += CGFloat(index) * 28
        f.origin.y -= CGFloat(index) * 28
        window.setFrame(f, display: false)
        window.makeKeyAndOrderFront(nil)
    }

    func deliverEventJSON(_ json: String) {
        let js = "window.__htEvent && window.__htEvent(\(json));"
        DispatchQueue.main.async { [weak self] in
            self?.webView.evaluateJavaScript(js, completionHandler: nil)
        }
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "quit" {
            NSApp.terminate(nil)
            return
        }
        if message.name == "ht" {
            app?.relayEvent(message.body, from: self)
        }
    }

    func windowWillClose(_ notification: Notification) {
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "ht")
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "quit")
        app?.windowWillClose(self)
    }
}

// MARK: - Launch picker

final class LaunchPickerController: NSObject {
    private var ideBox: NSButton!
    private var flowBox: NSButton!
    private var mapBox: NSButton!
    private var panel: NSPanel!
    var onOpen: ((Set<WindowKind>) -> Void)?
    var onCancel: (() -> Void)?

    func show() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 280),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        panel.title = "HackerTyper — Open Windows"
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.backgroundColor = NSColor(calibratedWhite: 0.14, alpha: 1)

        let content = NSView(frame: NSRect(x: 0, y: 0, width: 420, height: 280))
        content.autoresizingMask = [.width, .height]

        let title = NSTextField(labelWithString: "What should open?")
        title.font = NSFont.systemFont(ofSize: 16, weight: .semibold)
        title.textColor = .white
        title.frame = NSRect(x: 24, y: 220, width: 370, height: 24)

        let subtitle = NSTextField(wrappingLabelWithString: "Pure Attrappe — fake theatrical windows only. Multi-select allowed.")
        subtitle.font = NSFont.systemFont(ofSize: 12)
        subtitle.textColor = NSColor(calibratedWhite: 0.7, alpha: 1)
        subtitle.frame = NSRect(x: 24, y: 188, width: 370, height: 36)

        ideBox = checkbox("IDE (current code editor)", y: 150)
        flowBox = checkbox("Exploit-Flow (payload + live attack log)", y: 118)
        mapBox = checkbox("Map + Terminal (network map)", y: 86)
        ideBox.state = .on

        let openBtn = NSButton(frame: NSRect(x: 230, y: 24, width: 160, height: 32))
        openBtn.title = "Open Selected"
        openBtn.bezelStyle = .rounded
        openBtn.keyEquivalent = "\r"
        openBtn.target = self
        openBtn.action = #selector(openClicked)

        let cancelBtn = NSButton(frame: NSRect(x: 24, y: 24, width: 100, height: 32))
        cancelBtn.title = "Cancel"
        cancelBtn.bezelStyle = .rounded
        cancelBtn.keyEquivalent = "\u{1b}"
        cancelBtn.target = self
        cancelBtn.action = #selector(cancelClicked)

        content.addSubview(title)
        content.addSubview(subtitle)
        content.addSubview(ideBox)
        content.addSubview(flowBox)
        content.addSubview(mapBox)
        content.addSubview(openBtn)
        content.addSubview(cancelBtn)
        panel.contentView = content
        panel.center()
        panel.makeKeyAndOrderFront(nil)
        self.panel = panel
    }

    private func checkbox(_ title: String, y: CGFloat) -> NSButton {
        let b = NSButton(checkboxWithTitle: title, target: nil, action: nil)
        b.frame = NSRect(x: 28, y: y, width: 360, height: 24)
        b.font = NSFont.systemFont(ofSize: 13)
        return b
    }

    @objc private func openClicked() {
        var set = Set<WindowKind>()
        if ideBox.state == .on { set.insert(.ide) }
        if flowBox.state == .on { set.insert(.exploitFlow) }
        if mapBox.state == .on { set.insert(.mapTerminal) }
        if set.isEmpty { set.insert(.ide) }
        panel.close()
        onOpen?(set)
    }

    @objc private func cancelClicked() {
        panel.close()
        onCancel?()
    }
}

// MARK: - AppDelegate

@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var controllers: [HTWindowController] = []
    private var launchPicker: LaunchPickerController?
    private var cascadeIndex = 0
    private var dockFrames: [NSImage] = []
    private var dockFrameIndex = 0
    private var dockTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = buildMainMenu()
        startMatrixDockAnimation()
        showLaunchPicker()
        NSApp.activate(ignoringOtherApps: true)
    }

    private func startMatrixDockAnimation() {
        // Theatrical Matrix rain on the Dock tile (Finder icon stays static ICNS).
        dockFrames.removeAll()
        let base = Bundle.main.resourceURL?.appendingPathComponent("matrix-frames")
        if let base {
            for i in 0..<12 {
                let url = base.appendingPathComponent(String(format: "frame_%02d.png", i))
                if let img = NSImage(contentsOf: url) {
                    dockFrames.append(img)
                }
            }
        }
        guard !dockFrames.isEmpty else { return }
        dockTimer?.invalidate()
        dockTimer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in
            guard let self, !self.dockFrames.isEmpty else { return }
            let img = self.dockFrames[self.dockFrameIndex % self.dockFrames.count]
            self.dockFrameIndex += 1
            NSApp.dockTile.contentView = NSImageView(image: img)
            NSApp.dockTile.display()
        }
        if let t = dockTimer {
            RunLoop.main.add(t, forMode: .common)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            showLaunchPicker()
        }
        return true
    }

    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        windowOpenMenu()
    }

    private func buildMainMenu() -> NSMenu {
        let main = NSMenu()

        let appItem = NSMenuItem()
        main.addItem(appItem)
        let appMenu = NSMenu()
        appItem.submenu = appMenu
        appMenu.addItem(withTitle: "About HackerTyper", action: #selector(showAbout), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Open Windows…", action: #selector(showLaunchPickerAction), keyEquivalent: "o")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Quit HackerTyper", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        let winItem = NSMenuItem()
        main.addItem(winItem)
        let winMenu = NSMenu(title: "Window")
        winItem.submenu = winMenu
        for kind in WindowKind.allCases {
            let item = NSMenuItem(title: "Open \(kind.menuTitle)", action: #selector(openFromMenu(_:)), keyEquivalent: "")
            item.representedObject = kind.rawValue
            winMenu.addItem(item)
        }
        winMenu.addItem(NSMenuItem.separator())
        winMenu.addItem(withTitle: "Open Windows…", action: #selector(showLaunchPickerAction), keyEquivalent: "")

        return main
    }

    private func windowOpenMenu() -> NSMenu {
        let menu = NSMenu()
        for kind in WindowKind.allCases {
            let item = NSMenuItem(title: kind.menuTitle, action: #selector(openFromMenu(_:)), keyEquivalent: "")
            item.representedObject = kind.rawValue
            item.target = self
            menu.addItem(item)
        }
        menu.addItem(NSMenuItem.separator())
        let picker = NSMenuItem(title: "Open Windows…", action: #selector(showLaunchPickerAction), keyEquivalent: "")
        picker.target = self
        menu.addItem(picker)
        return menu
    }

    @objc private func showLaunchPickerAction() {
        showLaunchPicker()
    }

    @objc private func openFromMenu(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let kind = WindowKind(rawValue: raw) else { return }
        openWindow(kind)
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "HackerTyper"
        alert.informativeText = "Pure Attrappe / theatrical fake hacker IDE.\nNothing real. No network. No hacking."
        alert.runModal()
    }

    private func showLaunchPicker() {
        let picker = LaunchPickerController()
        launchPicker = picker
        picker.onOpen = { [weak self] kinds in
            guard let self else { return }
            self.launchPicker = nil
            for kind in WindowKind.allCases where kinds.contains(kind) {
                self.openWindow(kind)
            }
            NSApp.activate(ignoringOtherApps: true)
        }
        picker.onCancel = { [weak self] in
            self?.launchPicker = nil
        }
        picker.show()
    }

    @discardableResult
    func openWindow(_ kind: WindowKind) -> HTWindowController {
        if let existing = controllers.first(where: { $0.kind == kind }) {
            existing.window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return existing
        }
        let wc = HTWindowController(kind: kind, app: self)
        controllers.append(wc)
        wc.showCascaded(index: cascadeIndex)
        cascadeIndex += 1
        NSApp.activate(ignoringOtherApps: true)
        return wc
    }

    func windowWillClose(_ wc: HTWindowController) {
        controllers.removeAll { $0 === wc }
    }

    func relayEvent(_ body: Any, from origin: HTWindowController) {
        guard let dict = body as? [String: Any] else { return }
        guard JSONSerialization.isValidJSONObject(dict),
              let data = try? JSONSerialization.data(withJSONObject: dict),
              let json = String(data: data, encoding: .utf8) else { return }

        for wc in controllers where wc !== origin {
            wc.deliverEventJSON(json)
        }
    }

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.run()
    }
}
