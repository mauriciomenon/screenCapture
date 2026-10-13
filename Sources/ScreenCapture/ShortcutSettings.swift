import AppKit

@MainActor
final class ShortcutSettings: NSObject, NSWindowDelegate {
    private let preferences: Preferences
    private let shortcuts: GlobalShortcuts
    private let language: AppLanguage
    private var draft: [CaptureShortcut]
    private var recordingIndex: Int?
    private var buttons: [NSButton] = []
    private let message = NSTextField(wrappingLabelWithString: "")
    private let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 480, height: 380),
                                styleMask: [.titled, .closable], backing: .buffered, defer: false)

    init(preferences: Preferences, shortcuts: GlobalShortcuts) {
        self.preferences = preferences
        self.shortcuts = shortcuts
        self.language = preferences.appLanguage
        self.draft = preferences.shortcuts
        super.init()
    }

    func show() {
        guard shortcuts.suspend() else {
            let alert = NSAlert()
            alert.messageText = language.text("shortcuts.errorRestore")
            alert.runModal()
            return
        }
        buildPanel()
        let monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let consumed = MainActor.assumeIsolated { self?.receive(event) ?? false }
            return consumed ? nil : event
        }
        NSApp.activate(ignoringOtherApps: true)
        panel.center()
        panel.makeKeyAndOrderFront(nil)
        NSApp.runModal(for: panel)
        if let monitor { NSEvent.removeMonitor(monitor) }
        panel.orderOut(nil)
    }

    private func buildPanel() {
        panel.title = language.text("shortcuts.title")
        panel.delegate = self
        panel.isReleasedWhenClosed = false
        let content = NSStackView()
        content.orientation = .vertical
        content.alignment = .leading
        content.spacing = 12
        content.translatesAutoresizingMaskIntoConstraints = false
        for (index, binding) in draft.enumerated() {
            if index.isMultiple(of: CaptureMode.allCases.count) {
                let heading = NSTextField(labelWithString: language.text("menu.\(binding.action.rawValue)"))
                heading.font = .boldSystemFont(ofSize: NSFont.systemFontSize)
                content.addArrangedSubview(heading)
            }
            let label = NSTextField(labelWithString: binding.mode.title(in: language))
            let button = NSButton(title: binding.label(in: language), target: self, action: #selector(record(_:)))
            button.tag = index
            button.bezelStyle = .rounded
            button.setAccessibilityLabel("\(language.text("menu.\(binding.action.rawValue)")), " +
                                         binding.mode.title(in: language))
            button.widthAnchor.constraint(equalToConstant: 180).isActive = true
            buttons.append(button)
            let row = NSStackView(views: [label, NSView(), button])
            content.addArrangedSubview(row)
            row.widthAnchor.constraint(equalTo: content.widthAnchor).isActive = true
        }
        message.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        message.stringValue = language.text("shortcuts.help")
        content.addArrangedSubview(message)
        message.heightAnchor.constraint(greaterThanOrEqualToConstant: 34).isActive = true
        message.widthAnchor.constraint(equalTo: content.widthAnchor).isActive = true
        let restore = NSButton(title: language.text("shortcuts.restore"), target: self,
                               action: #selector(restoreDefaults))
        let cancel = NSButton(title: language.text("shortcuts.cancel"), target: self, action: #selector(cancel))
        cancel.keyEquivalent = "\u{1B}"
        let save = NSButton(title: language.text("shortcuts.save"), target: self, action: #selector(save))
        save.keyEquivalent = "\r"
        let actions = NSStackView(views: [restore, NSView(), cancel, save])
        content.addArrangedSubview(actions)
        actions.widthAnchor.constraint(equalTo: content.widthAnchor).isActive = true
        guard let view = panel.contentView else { return }
        view.addSubview(content)
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            content.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            content.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            content.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20)
        ])
        panel.setContentSize(NSSize(width: 480, height: content.fittingSize.height + 40))
    }

    @objc private func record(_ sender: NSButton) {
        recordingIndex = sender.tag
        refresh()
        sender.title = "\u{2026}"
        message.stringValue = language.text("shortcuts.recording")
    }

    private func receive(_ event: NSEvent) -> Bool {
        guard NSApp.modalWindow === panel, let index = recordingIndex else { return false }
        if event.keyCode == 53 {
            recordingIndex = nil
            refresh()
            return true
        }
        guard !event.isARepeat else { return true }
        do {
            var candidate = draft
            candidate[index] = try draft[index].recording(event)
            try CaptureShortcut.validate(candidate)
            draft = candidate
            recordingIndex = nil
            refresh()
        } catch let error as CaptureShortcut.ValidationError {
            showError(error.messageKey)
        } catch {
            showError("shortcuts.errorInvalid")
        }
        return true
    }

    @objc private func restoreDefaults() {
        draft = CaptureShortcut.defaults
        recordingIndex = nil
        refresh()
    }

    @objc private func save() {
        recordingIndex = nil
        refresh()
        guard shortcuts.apply(draft) else {
            showError("shortcuts.errorConflict")
            return
        }
        do {
            try preferences.setShortcuts(draft)
            NSApp.stopModal()
        } catch {
            let restored = shortcuts.apply(preferences.shortcuts)
            let suspended = shortcuts.suspend()
            showError(restored && suspended ? "shortcuts.errorSave" : "shortcuts.errorRestore")
        }
    }

    @objc private func cancel() {
        guard shortcuts.resume() else {
            showError("shortcuts.errorRestore")
            return
        }
        NSApp.stopModal()
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        cancel()
        return false
    }

    private func refresh() {
        for (button, binding) in zip(buttons, draft) { button.title = binding.label(in: language) }
        message.textColor = .secondaryLabelColor
        message.stringValue = language.text("shortcuts.help")
    }

    private func showError(_ key: String) {
        message.textColor = .systemRed
        message.stringValue = language.text(key)
    }
}
