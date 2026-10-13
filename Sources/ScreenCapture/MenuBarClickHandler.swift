import AppKit
import OSLog

@MainActor
final class MenuBarClickHandler {
    private let interval: TimeInterval
    private let currentAction: () -> MenuBarAction
    private let canCapture: () -> Bool
    private let capture: (MenuBarAction) -> Void
    private let openMenu: () -> Void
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

    func handle(type: NSEvent.EventType?, clickCount: Int = 0, control: Bool = false) {
        cancel()
        guard type != .leftMouseDown, type != .rightMouseDown else { return }
        let action = currentAction()
        guard type == .leftMouseUp, clickCount == 1, !control,
              action != .disabled, canCapture() else {
            openMenu()
            return
        }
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
            guard canCapture(), currentAction() == action else { return }
            capture(action)
        }
    }

    func cancel() {
        pending?.cancel()
        pending = nil
    }
}
