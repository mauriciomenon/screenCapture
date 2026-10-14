import AppKit
import OSLog

@MainActor
final class MenuBarClickHandler {
    private let interval: TimeInterval
    private let currentAction: () -> MenuBarAction
    private let canCapture: () -> Bool
    private let capture: (MenuBarAction) -> Void
    private let openMenu: () -> Void
    private var previousClickTime: TimeInterval?
    private var opensMenuOnMouseUp = false
    private(set) var pending: Task<Void, Never>?

    init(interval: TimeInterval = NSEvent.doubleClickInterval,
         currentAction: @escaping () -> MenuBarAction, canCapture: @escaping () -> Bool,
         capture: @escaping (MenuBarAction) -> Void, openMenu: @escaping () -> Void) {
        self.interval = interval
        self.currentAction = currentAction
        self.canCapture = canCapture
        self.capture = capture
        self.openMenu = openMenu
    }

    func handle(type: NSEvent.EventType?, clickCount: Int = 0,
                timestamp: TimeInterval? = nil, control: Bool = false) {
        let previousTime = previousClickTime
        let doubleClick = opensMenuOnMouseUp
        cancel()
        if type == .leftMouseDown {
            opensMenuOnMouseUp = clickCount > 1
            if let previousTime, let timestamp {
                let elapsed = timestamp - previousTime
                opensMenuOnMouseUp = opensMenuOnMouseUp || (elapsed >= 0 && elapsed < interval)
            }
            previousClickTime = timestamp
            return
        }
        guard type != .rightMouseDown else { return }
        let action = currentAction()
        guard type == .leftMouseUp, clickCount == 1, !doubleClick, !control,
              action != .disabled, canCapture() else {
            openMenu()
            return
        }
        previousClickTime = timestamp ?? previousTime
        pending = Task { [weak self, interval] in
            do {
                try await Task.sleep(for: .seconds(interval))
            } catch is CancellationError {
                return
            } catch {
                Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "menubar")
                    .error("Falha ao aguardar clique: \(error.localizedDescription, privacy: .public)")
                return
            }
            guard let self, !Task.isCancelled else { return }
            pending = nil
            previousClickTime = nil
            guard canCapture(), currentAction() == action else { return }
            capture(action)
        }
    }

    func cancel() {
        pending?.cancel()
        pending = nil
        previousClickTime = nil
        opensMenuOnMouseUp = false
    }
}
