import Carbon
import Observation
import OSLog

@MainActor
@Observable
final class GlobalShortcuts {
    private static let signature: OSType = 0x53434150
    private(set) var errorStatus: OSStatus?
    private(set) var bindings = CaptureShortcut.defaults
    private(set) var isSuspended = true
    @ObservationIgnored private var handler: EventHandlerRef?
    @ObservationIgnored private var registrations: [EventHotKeyRef] = []
    @ObservationIgnored private var onCapture: ((CaptureMode, CaptureAction) -> Void)?
    @ObservationIgnored private let logger = Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "shortcuts")

    func register(_ bindings: [CaptureShortcut] = CaptureShortcut.defaults,
                  onCapture: @escaping (CaptureMode, CaptureAction) -> Void) {
        self.onCapture = onCapture
        if handler == nil {
            do {
                try CaptureShortcut.validate(bindings)
            } catch {
                report("Validar atalhos iniciais", status: OSStatus(paramErr))
                return
            }
            self.bindings = bindings
            var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                         eventKind: UInt32(kEventHotKeyPressed))
            let status = InstallEventHandler(GetEventDispatcherTarget(), { _, event, context in
                guard let event, let context else { return OSStatus(eventNotHandledErr) }
                return MainActor.assumeIsolated {
                    Unmanaged<GlobalShortcuts>.fromOpaque(context).takeUnretainedValue().handle(event)
                }
            }, 1, &eventType, Unmanaged.passUnretained(self).toOpaque(), &handler)
            guard status == noErr else {
                report("Instalar atalhos globais", status: status)
                return
            }
        }
        _ = apply(bindings)
    }

    @discardableResult
    func suspend() -> Bool {
        var remaining: [EventHotKeyRef] = []
        for reference in registrations {
            let status = UnregisterEventHotKey(reference)
            if status != noErr {
                report("Remover atalho global", status: status)
                remaining.append(reference)
            }
        }
        registrations = remaining
        isSuspended = true
        return remaining.isEmpty
    }

    @discardableResult
    func resume() -> Bool {
        guard isSuspended else { return true }
        guard suspend(), registerBindings(bindings) else { return false }
        isSuspended = false
        errorStatus = nil
        return true
    }

    @discardableResult
    func apply(_ newBindings: [CaptureShortcut]) -> Bool {
        do {
            try CaptureShortcut.validate(newBindings)
        } catch {
            report("Validar atalhos", status: OSStatus(paramErr))
            return false
        }
        let wasSuspended = isSuspended
        guard suspend() else { return false }
        guard registerBindings(newBindings) else {
            let failure = errorStatus
            if !wasSuspended { _ = resume() }
            errorStatus = failure
            return false
        }
        bindings = newBindings
        isSuspended = false
        errorStatus = nil
        return true
    }

    func unregister() {
        guard suspend() else { return }
        if let handler {
            let status = RemoveEventHandler(handler)
            guard status == noErr else {
                report("Remover eventos de atalhos", status: status)
                return
            }
            self.handler = nil
        }
        onCapture = nil
    }

    private func registerBindings(_ bindings: [CaptureShortcut]) -> Bool {
        guard handler != nil else {
            report("Eventos de atalhos indisponiveis", status: OSStatus(eventNotHandledErr))
            return false
        }
        var symbolicKeys: Unmanaged<CFArray>?
        let result = CopySymbolicHotKeys(&symbolicKeys)
        guard result == noErr, let symbolicKeys else {
            report("Consultar atalhos do sistema", status: result == noErr ? OSStatus(paramErr) : result)
            return false
        }
        guard let systemShortcuts = symbolicKeys.takeRetainedValue() as? [[String: Any]] else {
            report("Ler atalhos do sistema", status: OSStatus(paramErr))
            return false
        }
        for (index, binding) in bindings.enumerated() where binding.isAssigned {
            if systemShortcuts.contains(where: {
                ($0[kHISymbolicHotKeyEnabled as String] as? Bool) == true &&
                ($0[kHISymbolicHotKeyCode as String] as? UInt32) == binding.keyCode &&
                ($0[kHISymbolicHotKeyModifiers as String] as? UInt32) == binding.modifiers
            }) {
                report("Atalho reservado pelo sistema", status: OSStatus(eventHotKeyExistsErr))
                _ = suspend()
                return false
            }
            var reference: EventHotKeyRef?
            let identifier = EventHotKeyID(signature: Self.signature, id: UInt32(index + 1))
            let status = RegisterEventHotKey(binding.keyCode, binding.modifiers, identifier,
                                             GetEventDispatcherTarget(), UInt32(kEventHotKeyExclusive), &reference)
            guard status == noErr, let reference else {
                report("Registrar \(binding.id)", status: status == noErr ? OSStatus(paramErr) : status)
                _ = suspend()
                return false
            }
            registrations.append(reference)
        }
        logger.info("Atalhos registrados: \(self.registrations.count)")
        return true
    }

    private func handle(_ event: EventRef) -> OSStatus {
        var identifier = EventHotKeyID()
        let status = GetEventParameter(event, EventParamName(kEventParamDirectObject),
                                       EventParamType(typeEventHotKeyID), nil,
                                       MemoryLayout<EventHotKeyID>.size, nil, &identifier)
        guard status == noErr else {
            report("Ler atalho global", status: status)
            return status
        }
        guard !isSuspended, identifier.signature == Self.signature,
              (1...UInt32(bindings.count)).contains(identifier.id) else { return OSStatus(eventNotHandledErr) }
        let binding = bindings[Int(identifier.id) - 1]
        guard binding.isAssigned else { return OSStatus(eventNotHandledErr) }
        logger.info("Atalho recebido: \(identifier.id), modo \(binding.mode.rawValue, privacy: .public)")
        onCapture?(binding.mode, binding.action)
        return noErr
    }

    private func report(_ operation: String, status: OSStatus) {
        errorStatus = status
        logger.error("\(operation, privacy: .public): \(status)")
    }
}
