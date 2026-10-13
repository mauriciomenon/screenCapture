import AppKit
import Carbon
import Testing
@testable import ScreenCapture

struct CaptureShortcutTests {
    @Test func preservesSixExistingDefaults() throws {
        let defaults = CaptureShortcut.defaults
        #expect(defaults.count == 9)
        #expect(Set(defaults.map(\.id)).count == 9)
        #expect(defaults.prefix(6).map(\.keyCode) == [18, 19, 20, 18, 19, 20])
        #expect(defaults.prefix(6).map(\.key) == ["1", "2", "3", "1", "2", "3"])
        #expect(defaults.prefix(3).allSatisfy { $0.action == .image && $0.modifiers == 6400 })
        #expect(defaults[3..<6].allSatisfy { $0.action == .text && $0.modifiers == 6912 })
        #expect(defaults.suffix(3).allSatisfy { $0.action == .video && !$0.isAssigned && $0.keyboardShortcut == nil })
        try CaptureShortcut.validate(defaults)
    }

    @Test(arguments: [UInt32(cmdKey), UInt32(controlKey), UInt32(optionKey), UInt32(cmdKey | shiftKey)])
    func acceptsShorterCombinations(_ modifiers: UInt32) throws {
        var draft = CaptureShortcut.defaults
        draft[3].modifiers = modifiers
        try CaptureShortcut.validate(draft)
        #expect(draft[3].keyEquivalent == "1")
    }

    @Test(arguments: [UInt32(0), UInt32(shiftKey)])
    func rejectsUnmodifiedAndShiftOnly(_ modifiers: UInt32) {
        var draft = CaptureShortcut.defaults
        draft[0].modifiers = modifiers
        #expect(throws: CaptureShortcut.ValidationError.modifiers) { try CaptureShortcut.validate(draft) }
    }

    @Test func rejectsDuplicatesAndReservedQuit() {
        var draft = CaptureShortcut.defaults
        draft[3].modifiers = draft[0].modifiers
        #expect(throws: CaptureShortcut.ValidationError.duplicate) { try CaptureShortcut.validate(draft) }
        draft = CaptureShortcut.defaults
        draft[3].keyCode = UInt32(kVK_ANSI_Q)
        draft[3].key = "q"
        draft[3].modifiers = UInt32(cmdKey)
        #expect(throws: CaptureShortcut.ValidationError.reserved) { try CaptureShortcut.validate(draft) }
    }

    @Test func detectsVideoConflictsAcrossAllGroups() throws {
        var draft = CaptureShortcut.defaults
        let image = draft[0]
        draft[6] = CaptureShortcut(mode: .region, action: .video, keyCode: image.keyCode,
                                   modifiers: image.modifiers, key: image.key)
        #expect(throws: CaptureShortcut.ValidationError.duplicate) { try CaptureShortcut.validate(draft) }
        draft[6].modifiers = UInt32(controlKey | optionKey)
        try CaptureShortcut.validate(draft)
        #expect(draft[6].isAssigned)
        #expect(draft[6].keyboardShortcut != nil)
        #expect(draft[6].id == "video.region")
        let decoded = try JSONDecoder().decode([CaptureShortcut].self, from: JSONEncoder().encode(draft))
        #expect(decoded == draft)
    }

    @Test func rejectsMalformedOrIncompleteBindings() {
        var draft = CaptureShortcut.defaults
        draft.removeLast()
        #expect(throws: CaptureShortcut.ValidationError.invalid) { try CaptureShortcut.validate(draft) }
        draft = CaptureShortcut.defaults
        draft[0].keyCode = UInt32(kVK_Command)
        #expect(throws: CaptureShortcut.ValidationError.invalid) { try CaptureShortcut.validate(draft) }
        draft = CaptureShortcut.defaults
        draft[0].key = ""
        #expect(throws: CaptureShortcut.ValidationError.invalid) { try CaptureShortcut.validate(draft) }
    }

    @Test @MainActor func recordsPhysicalKeyWithoutShiftedPunctuation() throws {
        let event = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero,
            modifierFlags: [.control, .shift], timestamp: 0, windowNumber: 0,
            context: nil, characters: "!", charactersIgnoringModifiers: "!", isARepeat: false,
            keyCode: UInt16(kVK_ANSI_1)))
        let recorded = try CaptureShortcut.defaults[3].recording(event)
        #expect(recorded.keyCode == UInt32(kVK_ANSI_1))
        #expect(recorded.modifiers == UInt32(controlKey | shiftKey))
        #expect(recorded.key == "1")
        #expect(recorded.eventModifiers == [.control, .shift])
    }

    @Test(arguments: [(kVK_F2, "\u{F705}"), (kVK_LeftArrow, "\u{F702}")])
    @MainActor func keepsSpecialKeysUsableInMenus(_ keyCode: Int, _ expected: String) throws {
        let event = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero,
            modifierFlags: [.control], timestamp: 0, windowNumber: 0,
            context: nil, characters: expected, charactersIgnoringModifiers: expected, isARepeat: false,
            keyCode: UInt16(keyCode)))
        let recorded = try CaptureShortcut.defaults[0].recording(event)
        #expect(recorded.key == expected)
        #expect(recorded.keyEquivalent == expected.first)
    }

    @Test @MainActor func deleteClearsAssignmentWithoutChangingActionOrMode() throws {
        let event = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero,
            modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil,
            characters: "\u{7F}", charactersIgnoringModifiers: "\u{7F}", isARepeat: false,
            keyCode: UInt16(kVK_Delete)))
        var draft = CaptureShortcut.defaults
        draft[0] = try draft[0].recording(event)
        #expect(!draft[0].isAssigned)
        #expect(draft[0].id == "image.region")
        #expect(draft[0].keyboardShortcut == nil)
        try CaptureShortcut.validate(draft)
    }
}
