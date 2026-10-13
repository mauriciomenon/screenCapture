import SwiftUI

@main
struct ScreenCaptureApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("ScreenCapture", systemImage: delegate.controller.isVideoCapture ? "record.circle"
                     : delegate.controller.isBusy ? "hourglass"
                     : delegate.controller.preferences.menuBarIcon.symbolName,
                     isInserted: .constant(usesLegacyMenu)) {
            CaptureMenu(controller: delegate.controller, preferences: delegate.controller.preferences,
                        shortcuts: delegate.shortcuts, start: delegate.start,
                        editShortcuts: delegate.editShortcuts, startVideo: delegate.startVideo)
        }
        .menuBarExtraStyle(.menu)
    }

    private var usesLegacyMenu: Bool {
        if #available(macOS 14.4, *) { return false }
        return true
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let controller = CaptureController()
    let shortcuts = GlobalShortcuts()
    private var statusBar: StatusBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if #available(macOS 14.4, *) {
            let menu = NSHostingMenu(rootView: CaptureMenu(
                controller: controller, preferences: controller.preferences, shortcuts: shortcuts,
                start: { [weak self] in self?.start($0, action: $1) },
                editShortcuts: { [weak self] in self?.editShortcuts() },
                startVideo: { [weak self] in self?.startVideo($0) }
            ))
            statusBar = StatusBarController(controller: controller, menu: menu) { [weak self] in
                self?.start($0, action: $1)
            }
        }
        if controller.preferences.directory == nil { controller.chooseDirectory() }
        shortcuts.register(controller.preferences.shortcuts) { [weak self] mode, action in
            Task { @MainActor [weak self] in
                guard NSApp.modalWindow == nil else { return }
                self?.start(mode, action: action)
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        statusBar?.shutdown()
        shortcuts.unregister()
    }

    func editShortcuts() {
        Task { @MainActor in
            guard !controller.isBusy, NSApp.modalWindow == nil else { return }
            ShortcutSettings(preferences: controller.preferences, shortcuts: shortcuts).show()
        }
    }

    func start(_ mode: CaptureMode, action: CaptureAction) {
        if action == .video, controller.isVideoCapture {
            controller.stopVideo()
            return
        }
        guard let display = selectedDisplay(for: mode) else { return }
        controller.start(mode, action: action, display: display)
    }

    func startVideo(_ mode: CaptureMode) {
        start(mode, action: .video)
    }

    private func selectedDisplay(for mode: CaptureMode) -> Int? {
        if mode == .display, let identifier = controller.preferences.displayID {
            guard let index = NSScreen.screens.firstIndex(where: { $0.captureDisplayID == identifier }) else {
                let alert = NSAlert()
                alert.messageText = controller.preferences.appLanguage.text("error.monitorUnavailable")
                alert.informativeText = controller.preferences.appLanguage.text("error.monitorDisconnected")
                NSApp.activate(ignoringOtherApps: true)
                alert.runModal()
                return nil
            }
            return index + 1
        }
        return 1
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        statusBar?.cancelPendingClick()
        guard controller.isBusy else { return .terminateNow }
        Task {
            await controller.cancelAndWait()
            sender.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }
}

private struct CaptureMenu: View {
    @Bindable var controller: CaptureController
    @Bindable var preferences: Preferences
    let shortcuts: GlobalShortcuts
    let start: (CaptureMode, CaptureAction) -> Void
    let editShortcuts: () -> Void
    let startVideo: (CaptureMode) -> Void
    private var language: AppLanguage { preferences.appLanguage }

    var body: some View {
        Text(controller.status)
        if let status = shortcuts.errorStatus { Text(language.text("error.shortcut", status)) }
        Divider()
        Section(language.text("menu.image")) { captureOptions(action: .image) }.disabled(controller.isBusy)
        Divider()
        Section(language.text("menu.text")) { captureOptions(action: .text) }.disabled(controller.isBusy)
        Divider()
        if controller.isVideoCapture {
            Button(language.text("menu.stopVideo")) { controller.stopVideo() }
        } else {
            Menu(language.text("menu.video")) {
                ForEach(preferences.shortcuts.filter { $0.action == .video }) { binding in
                    Button(binding.mode == .window && !supportsWindowVideo
                           ? language.text("video.windowRequirement") : binding.mode.title(in: language)) {
                        startVideo(binding.mode)
                    }
                    .keyboardShortcut(binding.keyboardShortcut)
                    .disabled(binding.mode == .window && !supportsWindowVideo)
                }
            }
            .disabled(controller.isBusy)
        }
        if controller.isBusy && !controller.isVideoCapture {
            Button(language.text("menu.cancel")) { controller.cancel() }
        }
        Divider()
        Menu(language.text("menu.settings")) { settings }.disabled(controller.isBusy)
        Divider()
        Button(language.text("menu.about")) { controller.showAbout() }
        Button(language.text("menu.quit")) { NSApplication.shared.terminate(nil) }.keyboardShortcut("q")
    }

    private var supportsWindowVideo: Bool {
        if #available(macOS 26, *) { return true }
        return false
    }

    private func captureOptions(action: CaptureAction) -> some View {
        ForEach(preferences.shortcuts.filter { $0.action == action }) { binding in
            Button(binding.mode.title(in: language)) { start(binding.mode, action) }
                .keyboardShortcut(binding.keyboardShortcut)
        }
    }

    @ViewBuilder
    private var settings: some View {
        Button(language.text("settings.shortcuts"), action: editShortcuts)
        Divider()
        Picker(language.text("settings.menuBarIcon"), selection: $preferences.menuBarIcon) {
            ForEach(MenuBarIcon.allCases) { icon in
                Label(icon.title(in: language), systemImage: icon.symbolName).tag(icon)
            }
        }
        .pickerStyle(.menu)
        Menu(language.text("settings.clickAction")) {
            if #available(macOS 14.4, *) {
                Picker(language.text("settings.clickAction"), selection: $preferences.menuBarAction) {
                    ForEach(MenuBarAction.allCases) { action in Text(action.title(in: language)).tag(action) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
                Divider()
                Text(language.text("clickAction.hint"))
            } else {
                Text(language.text("clickAction.requirement"))
            }
        }
        Menu(language.text("settings.appLanguage")) {
            Picker(language.text("settings.appLanguage"), selection: Binding(
                get: { preferences.appLanguage }, set: { controller.setAppLanguage($0) }
            )) {
                ForEach(AppLanguage.allCases) { language in Text(language.title).tag(language) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            Divider()
            Text(language.text("settings.systemLanguageNote"))
        }
        Picker(language.text("settings.timer"), selection: $preferences.delay) {
            ForEach(Preferences.delays, id: \.self) { delay in
                Text(delay == 0 ? language.text("settings.noDelay") : language.text("settings.delaySeconds", delay))
                    .tag(delay)
            }
        }
        .pickerStyle(.menu)
        Picker(language.text("settings.format"), selection: $preferences.format) {
            ForEach(CaptureFormat.allCases) { format in Text(format.rawValue.uppercased()).tag(format) }
        }
        .pickerStyle(.menu)
        Menu(language.text("settings.textLanguages")) {
            ForEach(OCRLanguage.allCases, id: \.self) { ocrLanguage in
                Toggle(ocrLanguage.title(in: language), isOn: Binding(
                    get: { preferences.languages.contains(ocrLanguage) },
                    set: { preferences.setLanguage(ocrLanguage, selected: $0) }
                ))
                .disabled(preferences.languages == [ocrLanguage])
            }
        }
        Menu(language.text("settings.destination")) {
            Button(language.text("settings.chooseFolder")) { controller.chooseDirectory() }
            Button(language.text("settings.openFolder")) { controller.openDirectory() }
                .disabled(preferences.directory == nil)
        }
        Menu(language.text("settings.output")) {
            Section(language.text("menu.image")) {
                Toggle(language.text("settings.copyImage"), isOn: $preferences.copyImages)
                Toggle(language.text("settings.saveImage"), isOn: $preferences.saveImages)
            }
            Divider()
            Section(language.text("menu.text")) {
                Toggle(language.text("settings.copyText"), isOn: $preferences.copyText)
                Toggle(language.text("settings.saveText"), isOn: $preferences.saveText)
            }
        }
        Picker(language.text("settings.monitor"), selection: $preferences.displayID) {
            Text(language.text("settings.mainMonitor")).tag(nil as UInt32?)
            ForEach(NSScreen.screens, id: \.self) { screen in
                if let identifier = screen.captureDisplayID {
                    Text(screen.localizedName).tag(Optional(identifier))
                }
            }
        }
        .pickerStyle(.menu)
        Divider()
        Button(language.text("settings.capturePermission")) { controller.openPrivacySettings() }
    }
}

private extension NSScreen {
    var captureDisplayID: UInt32? { deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? UInt32 }
}
