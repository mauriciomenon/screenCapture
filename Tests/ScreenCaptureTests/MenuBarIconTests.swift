import AppKit
import Testing
@testable import ScreenCapture

@MainActor
struct MenuBarIconTests {
    @Test(arguments: MenuBarIcon.allCases)
    func nativeSymbolExistsAndHasVisibleDimensions(_ icon: MenuBarIcon) throws {
        let image = try #require(NSImage(systemSymbolName: icon.symbolName, accessibilityDescription: nil))
        #expect(image.size.width > 0)
        #expect(image.size.height > 0)
    }
}
