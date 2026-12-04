import Testing
import Combine
import Foundation
@testable import SwiftRouting

@MainActor
struct RouterPresentModifierTests {

  struct Event: Equatable {
    let isPresented: Bool
    let routerId: UUID
  }

  @MainActor
  final class Recorder {
    private(set) var events: [Event] = []
    private var cancellable: AnyCancellable?

    init(router: Router, scope: RouterPresentScope) {
      cancellable = RouterPresentModifier.events(of: router, scope: scope).sink { [weak self] isPresented, emitter in
        self?.events.append(Event(isPresented: isPresented, routerId: emitter.id))
      }
    }
  }

  static func makeChild(of parent: Router) -> Router {
    Router(root: AnyRoute(wrapped: TestRoute.home), type: .presented("sheet"), parent: parent)
  }

  @MainActor
  struct TreeScope: RouterTestSuite {
    let router: Router

    @Test
    func ownSheetPresentedThenDismissed_return_bothEventsWithOwnRouter() {
      let recorder = Recorder(router: router, scope: .tree)

      router.present(TestRoute.settings)
      router.sheet = nil

      #expect(recorder.events == [
        Event(isPresented: true, routerId: router.id),
        Event(isPresented: false, routerId: router.id),
      ])
    }

    @Test
    func childSheetPresentedThenDismissed_return_bothEventsWithChildRouter() {
      let child = RouterPresentModifierTests.makeChild(of: router)
      let recorder = Recorder(router: router, scope: .tree)

      child.present(TestRoute.settings)
      child.sheet = nil

      #expect(recorder.events == [
        Event(isPresented: true, routerId: child.id),
        Event(isPresented: false, routerId: child.id),
      ])
    }

    @Test
    func childCoverPresented_return_eventWithChildRouter() {
      let child = RouterPresentModifierTests.makeChild(of: router)
      let recorder = Recorder(router: router, scope: .tree)

      child.cover(TestRoute.settings)

      #expect(recorder.events == [Event(isPresented: true, routerId: child.id)])
    }

    @Test
    func observedFromChild_parentSheetPresented_return_eventWithParentRouter() {
      let child = RouterPresentModifierTests.makeChild(of: router)
      let recorder = Recorder(router: child, scope: .tree)

      router.present(TestRoute.settings)

      #expect(recorder.events == [Event(isPresented: true, routerId: router.id)])
    }
  }

  @MainActor
  struct OwnScope: RouterTestSuite {
    let router: Router

    @Test
    func ownSheetPresentedThenDismissed_return_bothEvents() {
      let recorder = Recorder(router: router, scope: .own)

      router.present(TestRoute.settings)
      router.sheet = nil

      #expect(recorder.events == [
        Event(isPresented: true, routerId: router.id),
        Event(isPresented: false, routerId: router.id),
      ])
    }

    @Test
    func ownCoverPresentedThenDismissed_return_bothEvents() {
      let recorder = Recorder(router: router, scope: .own)

      router.cover(TestRoute.settings)
      router.cover = nil

      #expect(recorder.events == [
        Event(isPresented: true, routerId: router.id),
        Event(isPresented: false, routerId: router.id),
      ])
    }

    @Test
    func sheetPresentedAfterPush_return_event() {
      let recorder = Recorder(router: router, scope: .own)

      router.push(TestRoute.details(id: "42"))
      router.present(TestRoute.settings)

      #expect(recorder.events == [Event(isPresented: true, routerId: router.id)])
    }

    @Test
    func childSheetPresentedThenDismissed_return_noEvent() {
      let child = RouterPresentModifierTests.makeChild(of: router)
      let recorder = Recorder(router: router, scope: .own)

      child.present(TestRoute.settings)
      child.sheet = nil

      #expect(recorder.events.isEmpty)
    }

    @Test
    func childCoverPresented_return_noEvent() {
      let child = RouterPresentModifierTests.makeChild(of: router)
      let recorder = Recorder(router: router, scope: .own)

      child.cover(TestRoute.settings)

      #expect(recorder.events.isEmpty)
    }

    @Test
    func observedFromChild_parentSheetPresented_return_noEvent() {
      let child = RouterPresentModifierTests.makeChild(of: router)
      let recorder = Recorder(router: child, scope: .own)

      router.present(TestRoute.settings)

      #expect(recorder.events.isEmpty)
    }

    @Test
    func observedFromChild_childSheetPresented_return_eventWithChildRouter() {
      let child = RouterPresentModifierTests.makeChild(of: router)
      let recorder = Recorder(router: child, scope: .own)

      child.present(TestRoute.settings)

      #expect(recorder.events == [Event(isPresented: true, routerId: child.id)])
    }

    @Test
    func siblingTabSheetPresented_return_noEventWhileTreeScopeReceivesIt() {
      let tabRouter = TabRouter(tab: TestTabRoute.home, parent: router)
      let homeRouter = Router(root: AnyRoute(wrapped: TestRoute.home), type: TestTabRoute.home.type, parent: tabRouter)
      let settingsRouter = Router(
        root: AnyRoute(wrapped: TestRoute.settings),
        type: TestTabRoute.settings.type,
        parent: tabRouter
      )
      let ownRecorder = Recorder(router: homeRouter, scope: .own)
      let treeRecorder = Recorder(router: homeRouter, scope: .tree)

      settingsRouter.present(TestRoute.details(id: "42"))

      #expect(ownRecorder.events.isEmpty)
      #expect(treeRecorder.events == [Event(isPresented: true, routerId: settingsRouter.id)])
    }
  }
}
