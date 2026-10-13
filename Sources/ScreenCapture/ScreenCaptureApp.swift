import SwiftUI

@main
struct ScreenCaptureApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("ScreenCapture", systemImage: delegate.controller.isBusy ? "hourglass" : "camera.viewfinder") {
            CaptureMenu(controller: delegate.controller, preferences: delegate.controller.preferences,
                        shortcuts: delegate.shortcuts, start: delegate.start)
        }
        .menuBarExtraStyle(.menu)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let controller = CaptureController()
    let shortcuts = GlobalShortcuts()

    func applicationDidFinishLaunching(_ notification: Notification) {
        if controller.preferences.directory == nil { controller.chooseDirectory() }
        shortcuts.register { [weak self] mode, action in
            guard NSApp.modalWindow == nil else { return }
            self?.start(mode, action: action)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        shortcuts.unregister()
    }

    func start(_ mode: CaptureMode, action: CaptureAction) {
        var display = 1
        if mode == .display, let identifier = controller.preferences.displayID {
            guard let index = NSScreen.screens.firstIndex(where: { $0.captureDisplayID == identifier }) else {
                let alert = NSAlert()
                alert.messageText = "Monitor indisponivel"
                alert.informativeText = "O monitor escolhido foi desconectado. Escolha outro em Ajustes > Monitor."
                NSApp.activate(ignoringOtherApps: true)
                alert.runModal()
                return
            }
            display = index + 1
        }
        controller.start(mode, action: action, display: display)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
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

    var body: some View {
        Text(controller.status)
        if let error = shortcuts.error { Text(error) }
        Divider()
        Section("Imagem") { captureOptions(action: .image) }.disabled(controller.isBusy)
        Divider()
        Section("Texto") { captureOptions(action: .text) }.disabled(controller.isBusy)
        if controller.isBusy { Button("Cancelar") { controller.cancel() } }
        Divider()
        Menu("Ajustes") { settings }.disabled(controller.isBusy)
        Divider()
        Button("Sobre o ScreenCapture") {
            NSApp.orderFrontStandardAboutPanel(options: [
                .credits: NSAttributedString(string: "Autor: Mauricio Menon")
            ])
            NSApp.activate(ignoringOtherApps: true)
        }
        Button("Sair") { NSApplication.shared.terminate(nil) }.keyboardShortcut("q")
    }

    private func captureOptions(action: CaptureAction) -> some View {
        ForEach(GlobalShortcuts.bindings) { binding in
            Button(binding.mode.title) { start(binding.mode, action) }
                .keyboardShortcut(KeyEquivalent(binding.key), modifiers: action == .text
                                  ? [.control, .option, .command, .shift] : [.control, .option, .command])
        }
    }

    @ViewBuilder
    private var settings: some View {
        Picker("Temporizador", selection: $preferences.delay) {
            ForEach(Preferences.delays, id: \.self) { delay in
                Text(delay == 0 ? "Sem atraso" : "\(delay) segundos").tag(delay)
            }
        }
        .pickerStyle(.menu)
        Picker("Formato", selection: $preferences.format) {
            ForEach(CaptureFormat.allCases) { format in Text(format.rawValue.uppercased()).tag(format) }
        }
        .pickerStyle(.menu)
        Menu("Idiomas do texto") {
            ForEach(OCRLanguage.allCases, id: \.self) { language in
                Toggle(language.title, isOn: Binding(
                    get: { preferences.languages.contains(language) },
                    set: { preferences.setLanguage(language, selected: $0) }
                ))
                .disabled(preferences.languages == [language])
            }
        }
        Menu("Destino") {
            Button("Escolher pasta...") { controller.chooseDirectory() }
            Button("Abrir pasta de capturas") { controller.openDirectory() }.disabled(preferences.directory == nil)
        }
        Menu("Saida") {
            Section("Imagem") {
                Toggle("Copiar imagem", isOn: $preferences.copyImages)
                Toggle("Salvar imagem", isOn: $preferences.saveImages)
            }
            Divider()
            Section("Texto") {
                Toggle("Copiar texto", isOn: $preferences.copyText)
                Toggle("Salvar texto", isOn: $preferences.saveText)
            }
        }
        Picker("Monitor", selection: $preferences.displayID) {
            Text("Principal").tag(nil as UInt32?)
            ForEach(NSScreen.screens, id: \.self) { screen in
                if let identifier = screen.captureDisplayID {
                    Text(screen.localizedName).tag(Optional(identifier))
                }
            }
        }
        .pickerStyle(.menu)
        Divider()
        Button("Permissao de captura...") { controller.openPrivacySettings() }
    }
}

private extension NSScreen {
    var captureDisplayID: UInt32? { deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? UInt32 }
}
