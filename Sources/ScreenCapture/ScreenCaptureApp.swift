import SwiftUI

@main
struct ScreenCaptureApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("ScreenCapture", systemImage: delegate.controller.isBusy ? "hourglass" : "camera.viewfinder") {
            CaptureMenu(controller: delegate.controller, preferences: delegate.controller.preferences)
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let controller = CaptureController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        if controller.preferences.directory == nil { controller.chooseDirectory() }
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

    var body: some View {
        Text(controller.status)
        Divider()
        Menu("Capturar imagem") { captureOptions(action: .image) }.disabled(controller.isBusy)
        Menu("Copiar texto") { captureOptions(action: .text) }.disabled(controller.isBusy)
        if controller.isBusy { Button("Cancelar") { controller.cancel() } }
        Divider()
        Picker("Temporizador", selection: $preferences.delay) {
            ForEach(Preferences.delays, id: \.self) { delay in
                Text(delay == 0 ? "Sem atraso" : "\(delay) segundos").tag(delay)
            }
        }
        .disabled(controller.isBusy)
        Toggle("Copiar imagem automaticamente", isOn: $preferences.copyImages).disabled(controller.isBusy)
        Toggle("Salvar imagem automaticamente", isOn: $preferences.saveImages).disabled(controller.isBusy)
        Picker("Formato", selection: $preferences.format) {
            ForEach(CaptureFormat.allCases) { format in Text(format.rawValue.uppercased()).tag(format) }
        }
        .disabled(controller.isBusy)
        Button("Escolher pasta...") { controller.chooseDirectory() }.disabled(controller.isBusy)
        Button("Abrir pasta de capturas") { controller.openDirectory() }.disabled(preferences.directory == nil)
        Divider()
        Button("Permissao de captura...") { controller.openPrivacySettings() }
        Button("Sair") { NSApplication.shared.terminate(nil) }.keyboardShortcut("q")
    }

    @ViewBuilder
    private func captureOptions(action: CaptureAction) -> some View {
        ForEach(CaptureMode.allCases) { mode in
            if mode == .display, NSScreen.screens.count > 1 {
                Menu(mode.title) {
                    ForEach(Array(NSScreen.screens.enumerated()), id: \.offset) { index, screen in
                        Button(screen.localizedName) { controller.start(mode, action: action, display: index + 1) }
                    }
                }
            } else {
                Button(mode.title) { controller.start(mode, action: action) }
            }
        }
    }
}
