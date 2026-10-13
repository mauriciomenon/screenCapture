import Carbon
import Testing
@testable import ScreenCapture

@Suite(.serialized)
@MainActor
struct GlobalShortcutsTests {
    @Test func dispatchesVideoAfterUnassignedSlots() throws {
        var bindings = CaptureShortcut.defaults.map {
            CaptureShortcut(mode: $0.mode, action: $0.action, keyCode: 0, modifiers: 0, key: "")
        }
        bindings[8] = CaptureShortcut(mode: .display, action: .video, keyCode: UInt32(kVK_F19),
                                      modifiers: UInt32(controlKey | optionKey), key: "\u{F716}")
        var received: [(CaptureMode, CaptureAction)] = []
        let shortcuts = GlobalShortcuts()
        shortcuts.register(bindings) { received.append(($0, $1)) }
        defer { shortcuts.unregister() }
        try #require(shortcuts.errorStatus == nil)
        var event: EventRef?
        try #require(CreateEvent(nil, OSType(kEventClassKeyboard), UInt32(kEventHotKeyPressed),
                                 GetCurrentEventTime(), 0, &event) == noErr)
        let reference = try #require(event)
        defer { ReleaseEvent(reference) }
        var identifier = EventHotKeyID(signature: 0x53434150, id: 9)
        try #require(SetEventParameter(reference, EventParamName(kEventParamDirectObject),
                                      EventParamType(typeEventHotKeyID), MemoryLayout<EventHotKeyID>.size,
                                      &identifier) == noErr)
        #expect(SendEventToEventTarget(reference, GetEventDispatcherTarget()) == noErr)
        #expect(received.count == 1)
        #expect(received.first?.0 == .display)
        #expect(received.first?.1 == .video)
    }

    @Test func failedReconfigurationRestoresAllBindingsAndLeavesNoPartialRegistration() throws {
        var original = CaptureShortcut.defaults
        let codes = [kVK_F13, kVK_F14, kVK_F15]
        for index in original.indices where original[index].isAssigned {
            original[index].keyCode = UInt32(codes[index % 3])
            original[index].key = String(UnicodeScalar(0xF710 + index % 3)!)
        }
        let shortcuts = GlobalShortcuts()
        shortcuts.register(original) { _, _ in }
        defer { shortcuts.unregister() }
        try #require(shortcuts.errorStatus == nil)
        #expect(!shortcuts.isSuspended)

        #expect(shortcuts.suspend())
        #expect(shortcuts.isSuspended)
        #expect(shortcuts.resume())
        #expect(shortcuts.bindings == original)

        var occupied: EventHotKeyRef?
        let status = RegisterEventHotKey(UInt32(kVK_F16), original[1].modifiers,
            EventHotKeyID(signature: 0x54455354, id: 1), GetEventDispatcherTarget(),
            UInt32(kEventHotKeyExclusive), &occupied)
        try #require(status == noErr)
        let reference = try #require(occupied)
        defer { #expect(UnregisterEventHotKey(reference) == noErr) }
        var conflicting = original
        conflicting[1].keyCode = UInt32(kVK_F16)
        conflicting[1].key = "\u{F713}"
        #expect(!shortcuts.apply(conflicting))
        #expect(shortcuts.errorStatus == OSStatus(eventHotKeyExistsErr))
        #expect(shortcuts.bindings == original)
        #expect(!shortcuts.isSuspended)

        #expect(shortcuts.suspend())
        #expect(!shortcuts.apply(conflicting))
        #expect(shortcuts.isSuspended)
        #expect(shortcuts.bindings == original)
        #expect(shortcuts.resume())
        #expect(shortcuts.errorStatus == nil)
        shortcuts.unregister()
        let startup = GlobalShortcuts()
        startup.register(conflicting) { _, _ in }
        #expect(startup.errorStatus == OSStatus(eventHotKeyExistsErr))
        #expect(startup.bindings == conflicting)
        #expect(startup.isSuspended)
        #expect(startup.apply(original))
        startup.unregister()
        shortcuts.register(original) { _, _ in }
        #expect(shortcuts.errorStatus == nil)
        #expect(!shortcuts.isSuspended)
    }
}
