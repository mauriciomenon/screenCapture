import Carbon
import SwiftUI

struct CaptureShortcut: Codable, Equatable, Identifiable, Sendable {
    let mode: CaptureMode
    let action: CaptureAction
    var keyCode: UInt32
    var modifiers: UInt32
    var key: String

    var id: String { "\(action.rawValue).\(mode.rawValue)" }
    var isAssigned: Bool { !key.isEmpty }
    var keyEquivalent: Character { key.first ?? " " }
    var keyboardShortcut: KeyboardShortcut? {
        isAssigned ? KeyboardShortcut(KeyEquivalent(keyEquivalent), modifiers: eventModifiers) : nil
    }

    func label(in language: AppLanguage) -> String {
        isAssigned ? displayString : language.text("shortcuts.unassigned")
    }

    var eventModifiers: SwiftUI.EventModifiers {
        var result: SwiftUI.EventModifiers = []
        if modifiers & UInt32(controlKey) != 0 { result.insert(.control) }
        if modifiers & UInt32(optionKey) != 0 { result.insert(.option) }
        if modifiers & UInt32(shiftKey) != 0 { result.insert(.shift) }
        if modifiers & UInt32(cmdKey) != 0 { result.insert(.command) }
        return result
    }

    var displayString: String {
        let prefix = [(controlKey, "\u{2303}"), (optionKey, "\u{2325}"),
                      (shiftKey, "\u{21E7}"), (cmdKey, "\u{2318}")]
            .filter { modifiers & UInt32($0.0) != 0 }.map(\.1).joined()
        let special: [String: String] = [" ": "\u{2423}", "\t": "\u{21E5}", "\r": "\u{21A9}",
                                         "\u{1B}": "\u{238B}", "\u{7F}": "\u{232B}",
                                         "\u{F700}": "\u{2191}", "\u{F701}": "\u{2193}",
                                         "\u{F702}": "\u{2190}", "\u{F703}": "\u{2192}",
                                         "\u{F728}": "\u{2326}", "\u{F729}": "\u{2196}",
                                         "\u{F72B}": "\u{2198}", "\u{F72C}": "\u{21DE}",
                                         "\u{F72D}": "\u{21DF}", "\u{3}": "\u{2324}"]
        if let scalar = key.unicodeScalars.first, (0xF704...0xF726).contains(scalar.value) {
            return prefix + "F\(scalar.value - 0xF704 + 1)"
        }
        return prefix + (special[key] ?? key.uppercased())
    }

    static let defaults: [CaptureShortcut] = [CaptureAction.image, .text].flatMap { action in
        zip(CaptureMode.allCases, [("1", kVK_ANSI_1), ("2", kVK_ANSI_2), ("3", kVK_ANSI_3)]).map {
            CaptureShortcut(mode: $0.0, action: action, keyCode: UInt32($0.1.1),
                            modifiers: UInt32(controlKey | optionKey | cmdKey | (action == .text ? shiftKey : 0)),
                            key: $0.1.0)
        }
    } + CaptureMode.allCases.map {
        CaptureShortcut(mode: $0, action: .video, keyCode: 0, modifiers: 0, key: "")
    }

    enum ValidationError: Error {
        case invalid, modifiers, reserved, duplicate

        var messageKey: String {
            switch self {
            case .invalid: "shortcuts.errorInvalid"
            case .modifiers: "shortcuts.errorModifiers"
            case .reserved: "shortcuts.errorReserved"
            case .duplicate: "shortcuts.errorDuplicate"
            }
        }
    }

    static func validate(_ shortcuts: [CaptureShortcut]) throws {
        guard shortcuts.map(\.id) == defaults.map(\.id) else { throw ValidationError.invalid }
        var combinations = Set<String>()
        for shortcut in shortcuts {
            if !shortcut.isAssigned {
                guard shortcut.keyCode == 0, shortcut.modifiers == 0 else { throw ValidationError.invalid }
                continue
            }
            let primary = UInt32(controlKey | optionKey | cmdKey)
            let allowed = primary | UInt32(shiftKey)
            guard shortcut.key.count == 1, shortcut.keyCode <= 127,
                  ![54, 55, 56, 57, 58, 59, 60, 61, 62, 63].contains(shortcut.keyCode),
                  shortcut.modifiers & ~allowed == 0 else { throw ValidationError.invalid }
            guard shortcut.modifiers & primary != 0 else { throw ValidationError.modifiers }
            if shortcut.modifiers == UInt32(cmdKey),
               shortcut.keyCode == UInt32(kVK_ANSI_Q) || shortcut.key == "q" {
                throw ValidationError.reserved
            }
            guard combinations.insert("\(shortcut.keyCode):\(shortcut.modifiers)").inserted else {
                throw ValidationError.duplicate
            }
        }
    }

    @MainActor
    func recording(_ event: NSEvent) throws -> Self {
        var updated = self
        updated.keyCode = UInt32(event.keyCode)
        updated.modifiers = 0
        for (flag, mask) in [(NSEvent.ModifierFlags.control, controlKey), (.option, optionKey),
                             (.shift, shiftKey), (.command, cmdKey)] where event.modifierFlags.contains(flag) {
            updated.modifiers |= UInt32(mask)
        }
        if [kVK_Delete, kVK_ForwardDelete].contains(Int(event.keyCode)), updated.modifiers == 0 {
            return CaptureShortcut(mode: mode, action: action, keyCode: 0, modifiers: 0, key: "")
        }
        let functionCodes = [kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8,
                             kVK_F9, kVK_F10, kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15,
                             kVK_F16, kVK_F17, kVK_F18, kVK_F19, kVK_F20]
        if let index = functionCodes.firstIndex(of: Int(event.keyCode)),
           let scalar = UnicodeScalar(0xF704 + index) {
            updated.key = String(scalar)
            return updated
        }
        let special = [kVK_UpArrow: "\u{F700}", kVK_DownArrow: "\u{F701}",
                       kVK_LeftArrow: "\u{F702}", kVK_RightArrow: "\u{F703}",
                       kVK_ForwardDelete: "\u{F728}", kVK_Home: "\u{F729}", kVK_End: "\u{F72B}",
                       kVK_PageUp: "\u{F72C}", kVK_PageDown: "\u{F72D}", kVK_Delete: "\u{7F}",
                       kVK_Return: "\r", kVK_ANSI_KeypadEnter: "\u{3}", kVK_Tab: "\t", kVK_Space: " "]
        if let key = special[Int(event.keyCode)] {
            updated.key = key
            return updated
        }
        let source = TISCopyCurrentKeyboardLayoutInputSource().takeRetainedValue()
        guard let property = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else {
            throw ValidationError.invalid
        }
        let data = unsafeBitCast(property, to: CFData.self)
        let layout = UnsafeRawPointer(CFDataGetBytePtr(data)).assumingMemoryBound(to: UCKeyboardLayout.self)
        var deadKeyState: UInt32 = 0
        var length = 0
        var characters = [UniChar](repeating: 0, count: 4)
        let status = UCKeyTranslate(layout, event.keyCode, UInt16(kUCKeyActionDisplay), 0,
                                    UInt32(LMGetKbdType()), OptionBits(kUCKeyTranslateNoDeadKeysMask),
                                    &deadKeyState, characters.count, &length, &characters)
        guard status == noErr, length > 0 else { throw ValidationError.invalid }
        updated.key = String(utf16CodeUnits: characters, count: length).lowercased()
        return updated
    }

    private enum CodingKeys: String, CodingKey { case mode, action, keyCode, modifiers, key }

    init(mode: CaptureMode, action: CaptureAction, keyCode: UInt32, modifiers: UInt32, key: String) {
        self.mode = mode
        self.action = action
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.key = key
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        guard let mode = CaptureMode(rawValue: try values.decode(String.self, forKey: .mode)) else {
            throw ValidationError.invalid
        }
        guard let action = CaptureAction(rawValue: try values.decode(String.self, forKey: .action)) else {
            throw ValidationError.invalid
        }
        self.init(mode: mode, action: action,
                  keyCode: try values.decode(UInt32.self, forKey: .keyCode),
                  modifiers: try values.decode(UInt32.self, forKey: .modifiers),
                  key: try values.decode(String.self, forKey: .key))
    }

    func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(mode.rawValue, forKey: .mode)
        try values.encode(action.rawValue, forKey: .action)
        try values.encode(keyCode, forKey: .keyCode)
        try values.encode(modifiers, forKey: .modifiers)
        try values.encode(key, forKey: .key)
    }
}
