#if os(macOS)
import SwiftUI
import Testing
@testable import SwiftRouting

@MainActor
struct RoutingViewTabTagTests {

  @MainActor
  struct Selection {
    @Test
    func givenUntaggedRoutingViews_whenBindingIsSettings_thenOnlySettingsIsRendered() {
      let recorder = RenderRecorder()
      let tab = Binding<TestTabRoute>(get: { .settings }, set: { _ in })
      render(
        RoutingTabView(tab: tab, destination: TestRouteDestination.self) { destination in
          RoutingView(tab: TestTabRoute.home, destination: destination, root: .home) {
            RenderProbe(name: "home", recorder: recorder)
          }
          .tabItem { Text("Home") }
          RoutingView(tab: TestTabRoute.settings, destination: destination, root: .settings) {
            RenderProbe(name: "settings", recorder: recorder)
          }
          .tabItem { Text("Settings") }
        },
        until: { !recorder.rendered.isEmpty }
      )
      #expect(Set(recorder.rendered) == ["settings"], "rendered: \(recorder.rendered)")
    }

    @Test
    func givenExplicitlyTaggedRoutingViews_whenBindingIsSettings_thenOnlySettingsIsRendered() {
      let recorder = RenderRecorder()
      let tab = Binding<TestTabRoute>(get: { .settings }, set: { _ in })
      render(
        RoutingTabView(tab: tab, destination: TestRouteDestination.self) { destination in
          RoutingView(tab: TestTabRoute.home, destination: destination, root: .home) {
            RenderProbe(name: "home", recorder: recorder)
          }
          .tag(TestTabRoute.home)
          .tabItem { Text("Home") }
          RoutingView(tab: TestTabRoute.settings, destination: destination, root: .settings) {
            RenderProbe(name: "settings", recorder: recorder)
          }
          .tag(TestTabRoute.settings)
          .tabItem { Text("Settings") }
        },
        until: { !recorder.rendered.isEmpty }
      )
      #expect(Set(recorder.rendered) == ["settings"], "rendered: \(recorder.rendered)")
    }
  }

  @MainActor
  struct Tag {
    @available(macOS 15, *)
    @Test
    func givenRouteRootInitializer_whenReadingContainerValues_thenTabTagIsApplied() {
      let recorder = RenderRecorder()
      render(
        TagReader(
          expected: .settings,
          recorder: recorder,
          content: RoutingView(tab: TestTabRoute.settings, destination: TestRouteDestination.self, root: .home)
        ),
        until: { recorder.hasTag }
      )
      #expect(recorder.hasTag, "no .settings tag; tag = \(String(describing: recorder.tag))")
    }

    @available(macOS 15, *)
    @Test
    func givenCustomContentInitializer_whenReadingContainerValues_thenTabTagIsApplied() {
      let recorder = RenderRecorder()
      render(
        TagReader(
          expected: .settings,
          recorder: recorder,
          content: RoutingView(tab: TestTabRoute.settings, destination: TestRouteDestination.self, root: .home) {
            Text("custom")
          }
        ),
        until: { recorder.hasTag }
      )
      #expect(recorder.hasTag, "no .settings tag; tag = \(String(describing: recorder.tag))")
    }
  }
}
#endif
