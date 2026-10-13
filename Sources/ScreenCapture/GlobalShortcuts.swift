import Carbon
import Observation
import OSLog

@MainActor
@Observable
final class GlobalShortcuts {
    struct Binding: Identifiable {
        let mode: CaptureMode
        let key: Character
        let keyCode: UInt32
        var id: CaptureMode { mode }
    }

    static let bindings = [
        Binding(mode: .region, key: "1", keyCode: UInt32(kVK_ANSI_1)),
        Binding(mode: .window, key: "2", keyCode: UInt32(kVK_ANSI_2)),
        Binding(mode: .display, key: "3", keyCode: UInt32(kVK_ANSI_3))
    ]
    private static let signature: OSType = 0x53434150
    private(set) var errorStatus: OSStatus?
    @ObservationIgnored private var handler: EventHandlerRef?
    @ObservationIgnored private var registrations: [EventHotKeyRef] = []
    @ObservationIgnored private var onCapture: ((CaptureMode, CaptureAction) -> Void)?
    @ObservationIgnored private let logger = Logger(subsystem: "com.mauriciomenon.ScreenCapture", category: "shortcuts")

    func register(onCapture: @escaping (CaptureMode, CaptureAction) -> Void) {
        self.onCapture = onCapture
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let result = InstallEventHandler(GetEventDispatcherTarget(), { _, event, context in
            guard let event, let context else { return OSStatus(eventNotHandledErr) }
            return MainActor.assumeIsolated {
                Unmanaged<GlobalShortcuts>.fromOpaque(context).takeUnretainedValue().handle(event)
            }
        }, 1, &eventType, Unmanaged.passUnretained(self).toOpaque(), &handler)
        guard result == noErr else {
            report("Instalar atalhos globais", status: result)
            return
        }
        for (actionIndex, action) in [CaptureAction.image, .text].enumerated() {
            let modifiers = UInt32(controlKey | optionKey | cmdKey | (action == .text ? shiftKey : 0))
            for (index, binding) in Self.bindings.enumerated() {
                var reference: EventHotKeyRef?
                let identifier = EventHotKeyID(signature: Self.signature,
                                               id: UInt32(actionIndex * Self.bindings.count + index + 1))
                let status = RegisterEventHotKey(binding.keyCode, modifiers, identifier,
                                                 GetEventDispatcherTarget(), UInt32(kEventHotKeyExclusive), &reference)
                if status == noErr, let reference {
                    registrations.append(reference)
                } else {
                    report("Registrar \(binding.mode.rawValue), \(action == .image ? "imagem" : "texto")",
                           status: status)
                }
            }
        }
        logger.info("Atalhos registrados: \(self.registrations.count)")
    }

    func unregister() {
        for reference in registrations {
            let status = UnregisterEventHotKey(reference)
            if status != noErr { report("Remover atalho global", status: status) }
        }
        registrations.removeAll()
        if let handler {
            let status = RemoveEventHandler(handler)
            if status != noErr { report("Remover eventos de atalhos", status: status) }
            self.handler = nil
        }
        onCapture = nil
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
        guard identifier.signature == Self.signature,
              (1...UInt32(2 * Self.bindings.count)).contains(identifier.id) else {
            return OSStatus(eventNotHandledErr)
        }
        let index = Int(identifier.id) - 1
        let binding = Self.bindings[index % Self.bindings.count]
        logger.info("Atalho recebido: \(identifier.id), modo \(binding.mode.rawValue, privacy: .public)")
        onCapture?(binding.mode, index < Self.bindings.count ? .image : .text)
        return noErr
    }

    private func report(_ operation: String, status: OSStatus) {
        errorStatus = status
        logger.error("\(operation, privacy: .public): \(status)")
    }
}
