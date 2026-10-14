import AppKit
import Testing
@testable import ScreenCapture

@MainActor
struct MenuBarClickHandlerTests {
    @Test(arguments: MenuBarAction.allCases.filter { $0 != .disabled })
    func singleClickDefersAndRunsTheSelectedActionOnce(_ action: MenuBarAction) async {
        let probe = ClickProbe(action: action)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1)
        #expect(probe.handler.pending == nil)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        #expect(probe.captures.isEmpty)
        await probe.handler.pending?.value
        #expect(probe.captures == [action])
        #expect(probe.menus == 0)
        #expect(probe.handler.pending == nil)
    }

    @Test func disabledActionOpensMenuImmediately() {
        let probe = ClickProbe(action: .disabled)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        #expect(probe.menus == 1)
        #expect(probe.captures.isEmpty)
        #expect(probe.handler.pending == nil)
    }

    @Test func secondMouseDownCancelsBeforeTheSecondMouseUp() async {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        let first = probe.handler.pending
        probe.handler.handle(type: .leftMouseDown, clickCount: 2)
        await first?.value
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 0)
        probe.handler.handle(type: .leftMouseUp, clickCount: 2)
        #expect(probe.menus == 1)
        #expect(probe.handler.pending == nil)
    }

    @Test(arguments: [false, true])
    func repeatedSingleCountsOpenMenuEvenWhenSecondReleaseIsLate(_ firstReleaseArrives: Bool) async {
        let probe = ClickProbe(interval: 0.5)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 10)
        if firstReleaseArrives {
            probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: 10.125)
        }
        let first = probe.handler.pending
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 10.375)
        await first?.value
        #expect(probe.handler.pending == nil)
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 0)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: 11)
        #expect(probe.menus == 1)
        #expect(probe.handler.pending == nil)
        probe.handler.cancel()
    }

    @Test func measuresIntervalAfterReleasingTheFirstClick() {
        let probe = ClickProbe(interval: 0.5)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 10)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: 11)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 11.125)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: 11.25)
        #expect(probe.menus == 1)
        #expect(probe.captures.isEmpty)
        #expect(probe.handler.pending == nil)
        probe.handler.cancel()
    }

    @Test(arguments: [9.0, 10.625, 11.0])
    func clicksOutsideTheIntervalRemainSingle(_ nextPress: TimeInterval) {
        let probe = ClickProbe(interval: 0.5)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 10)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: 10.125)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: nextPress)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: nextPress + 0.125)
        #expect(probe.menus == 0)
        #expect(probe.handler.pending != nil)
        probe.handler.cancel()
    }

    @Test func cancellationClearsTheClickSequence() {
        let probe = ClickProbe(interval: 0.5)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 10)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: 10.125)
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 10.25)
        probe.handler.cancel()
        probe.handler.handle(type: .leftMouseDown, clickCount: 1, timestamp: 10.375)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, timestamp: 10.5)
        #expect(probe.menus == 0)
        #expect(probe.handler.pending != nil)
        probe.handler.cancel()
    }

    @Test func preservesTheSecondPressCountWhenTheReleaseCountResets() {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseDown, clickCount: 2)
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        #expect(probe.menus == 1)
        #expect(probe.handler.pending == nil)
        probe.handler.cancel()
    }

    @Test(arguments: [NSEvent.EventType.rightMouseUp, .keyDown])
    func menuGestureCancelsPendingCapture(_ type: NSEvent.EventType) async {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        let first = probe.handler.pending
        if type == .rightMouseUp {
            probe.handler.handle(type: .rightMouseDown)
            #expect(probe.handler.pending == nil)
        }
        probe.handler.handle(type: type)
        await first?.value
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 1)
    }

    @Test func controlClickOpensMenuWithoutCapture() async {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        let first = probe.handler.pending
        probe.handler.handle(type: .leftMouseUp, clickCount: 1, control: true)
        await first?.value
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 1)
    }

    @Test func activationWithoutMouseEventOpensMenu() {
        let probe = ClickProbe()
        probe.handler.handle(type: nil)
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 1)
    }

    @Test func busyAppOpensMenuInsteadOfStartingAnotherCapture() {
        let probe = ClickProbe()
        probe.available = false
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 1)
        #expect(probe.handler.pending == nil)
    }

    @Test func rechecksAvailabilityBeforeCapturing() async {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        probe.available = false
        await probe.handler.pending?.value
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 0)
    }

    @Test(arguments: [MenuBarAction.disabled, .textWindow])
    func changedPreferenceDiscardsPendingAction(_ action: MenuBarAction) async {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        probe.action = action
        await probe.handler.pending?.value
        #expect(probe.captures.isEmpty)
        #expect(probe.menus == 0)
    }

    @Test func cancellationPreventsCapture() async {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        let first = probe.handler.pending
        probe.handler.cancel()
        await first?.value
        #expect(probe.captures.isEmpty)
        #expect(probe.handler.pending == nil)
    }

    @Test func supersededTaskDoesNotClearTheNewPendingClick() async {
        let probe = ClickProbe()
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        let first = probe.handler.pending
        probe.handler.handle(type: .leftMouseUp, clickCount: 1)
        let second = probe.handler.pending
        await first?.value
        await second?.value
        #expect(probe.captures == [.imageRegion])
        #expect(probe.menus == 0)
    }
}

@MainActor
private final class ClickProbe {
    var action: MenuBarAction
    let interval: TimeInterval
    var available = true
    var captures: [MenuBarAction] = []
    var menus = 0
    lazy var handler = MenuBarClickHandler(
        interval: interval,
        currentAction: { [unowned self] in action },
        canCapture: { [unowned self] in available },
        capture: { [unowned self] in captures.append($0) },
        openMenu: { [unowned self] in menus += 1 }
    )

    init(action: MenuBarAction = .imageRegion, interval: TimeInterval = 0) {
        self.action = action
        self.interval = interval
    }
}
