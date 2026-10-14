import AppKit
import Observation

@MainActor
final class StatusBarController: NSObject {
    private let controller: CaptureController
    private let menu: NSMenu
    private let start: (CaptureMode, CaptureAction) -> Void
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var active = true
    private lazy var clicks = MenuBarClickHandler(
        currentAction: { [weak self] in self?.controller.preferences.menuBarAction ?? .disabled },
        canCapture: { [weak self] in self?.controller.isBusy == false && NSApp.modalWindow == nil },
        capture: { [weak self] selection in
            guard let capture = selection.capture else { return }
            self?.start(capture.mode, capture.action)
        },
        openMenu: { [weak self] in self?.showMenu() }
    )

    init(controller: CaptureController, menu: NSMenu, start: @escaping (CaptureMode, CaptureAction) -> Void) {
        self.controller = controller
        self.menu = menu
        self.start = start
        super.init()
        item.autosaveName = "ScreenCapture"
        if let button = item.button {
            button.target = self
            button.action = #selector(clicked)
            button.sendAction(on: [.leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp])
            button.setAccessibilityLabel("ScreenCapture")
        }
        observeState()
    }

    func cancelPendingClick() { clicks.cancel() }

    func shutdown() {
        active = false
        clicks.cancel()
        NSStatusBar.system.removeStatusItem(item)
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        let type = event?.type
        let clickCount = type == .leftMouseDown || type == .leftMouseUp ? event?.clickCount ?? 0 : 0
        clicks.handle(type: type, clickCount: clickCount,
                      timestamp: event?.timestamp,
                      control: event?.modifierFlags.contains(.control) ?? false)
    }

    @objc private func showAccessibleMenu() -> Bool {
        showMenu()
        return true
    }

    private func showMenu() {
        clicks.cancel()
        guard let button = item.button else { return }
        button.highlight(true)
        defer { button.highlight(false) }
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.minY), in: button)
    }

    private func observeState() {
        guard active else { return }
        withObservationTracking {
            let preferences = controller.preferences
            let symbol = controller.isVideoCapture ? "record.circle"
                : controller.isBusy ? "hourglass" : preferences.menuBarIcon.symbolName
            let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
            image?.isTemplate = true
            item.button?.image = image
            let opensMenu = preferences.menuBarAction == .disabled || controller.isBusy
            if opensMenu { clicks.cancel() }
            item.menu = opensMenu ? menu : nil
            let language = preferences.appLanguage
            item.button?.toolTip = opensMenu ? "ScreenCapture" : preferences.menuBarAction.title(in: language)
            item.button?.setAccessibilityHelp(opensMenu ? nil : language.text("clickAction.hint"))
            item.button?.setAccessibilityCustomActions([
                NSAccessibilityCustomAction(name: language.text("clickAction.openMenu"),
                                            target: self, selector: #selector(showAccessibleMenu))
            ])
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in self?.observeState() }
        }
    }
}
