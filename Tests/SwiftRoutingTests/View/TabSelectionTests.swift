#if os(macOS)
import SwiftUI
import Testing
@testable import SwiftRouting

@MainActor
struct TabSelectionTests {

  @MainActor
  struct ExplicitTag {
    @Test
    func givenRoutingTabViewWithTaggedRoutingViews_whenBindingIsSettings_thenOnlySettingsIsRendered() {
      let recorder = RenderRecorder()
      let tab = Binding<TestTabRoute>(get: { .settings }, set: { _ in })
      render(
        RoutingTabView(tab: tab, destination: TestRouteDestination.self) { destination in
          RoutingView(tab: TestTabRoute.home, destination: destination, root: .home) {
            RenderProbe(name: "home", recorder: recorder)
          }
          .tabItem { Text("Home") }
          .tag(TestTabRoute.home)
          RoutingView(tab: TestTabRoute.settings, destination: destination, root: .settings) {
            RenderProbe(name: "settings", recorder: recorder)
          }
          .tabItem { Text("Settings") }
          .tag(TestTabRoute.settings)
        },
        until: { !recorder.rendered.isEmpty }
      )
      #expect(Set(recorder.rendered) == ["settings"], "rendered: \(recorder.rendered)")
    }

    @Test
    func givenNativeTabViewWithTaggedRoutingViews_whenBindingIsSettings_thenOnlySettingsIsRendered() {
      let recorder = RenderRecorder()
      let tabRouter = TabRouter(tab: TestTabRoute.home, parent: Router(configuration: Configuration()))
      let tab = Binding<TestTabRoute>(get: { .settings }, set: { _ in })
      render(
        TabView(selection: .tabToRoot(for: tab, in: tabRouter)) {
          RoutingView(tab: TestTabRoute.home, destination: TestRouteDestination.self, root: .home) {
            RenderProbe(name: "home", recorder: recorder)
          }
          .tabItem { Text("Home") }
          .tag(TestTabRoute.home)
          RoutingView(tab: TestTabRoute.settings, destination: TestRouteDestination.self, root: .settings) {
            RenderProbe(name: "settings", recorder: recorder)
          }
          .tabItem { Text("Settings") }
          .tag(TestTabRoute.settings)
        },
        until: { !recorder.rendered.isEmpty }
      )
      #expect(Set(recorder.rendered) == ["settings"], "rendered: \(recorder.rendered)")
    }
  }
}
#endif
