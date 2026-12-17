#if os(macOS)
import AppKit
import SwiftUI
import Testing
@testable import SwiftRouting

@MainActor
struct RoutingViewTabTagTests {

  @MainActor
  final class Recorder {
    var rendered: [String] = []
    var hasTag = false
    var tag: TestTabRoute?
  }

  /// Records its name each time its body is evaluated.
  private struct Probe: View {
    let name: String
    let recorder: Recorder

    var body: some View {
      recorder.rendered.append(name)
      return Text(name)
    }
  }

  /// Hosts the view and lays it out synchronously, then lets the run loop settle
  /// in small steps until `condition` holds (bounded by `timeout`).
  private func render(
    _ view: some View,
    timeout: TimeInterval = 2,
    until condition: () -> Bool = { true }
  ) {
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 400, height: 400),
      styleMask: [.titled], backing: .buffered, defer: false
    )
    window.contentView = NSHostingView(rootView: view)
    window.contentView?.layoutSubtreeIfNeeded()
    let deadline = Date().addingTimeInterval(timeout)
    while !condition(), Date() < deadline {
      RunLoop.main.run(until: Date().addingTimeInterval(0.01))
      window.contentView?.layoutSubtreeIfNeeded()
    }
    window.contentView = nil
  }
}

extension RoutingViewTabTagTests {

  @Test
  func givenUntaggedRoutingViews_whenBindingIsSettings_thenOnlySettingsIsRendered() {
    let recorder = Recorder()
    let tab = Binding<TestTabRoute>(get: { .settings }, set: { _ in })
    render(
      RoutingTabView(tab: tab, destination: TestRouteDestination.self) { destination in
        RoutingView(tab: TestTabRoute.home, destination: destination, root: .home) {
          Probe(name: "home", recorder: recorder)
        }
        .tabItem { Text("Home") }
        RoutingView(tab: TestTabRoute.settings, destination: destination, root: .settings) {
          Probe(name: "settings", recorder: recorder)
        }
        .tabItem { Text("Settings") }
      },
      until: { !recorder.rendered.isEmpty }
    )
    // Let any extra (wrong) tab render before asserting.
    render(EmptyView(), timeout: 0.05, until: { false })
    #expect(Set(recorder.rendered) == ["settings"], "rendered: \(recorder.rendered)")
  }

  @available(macOS 15, *)
  @Test
  func givenRouteRootInitializer_whenReadingContainerValues_thenTabTagIsApplied() {
    let recorder = Recorder()
    render(
      Group(subviews: RoutingView(tab: TestTabRoute.settings, destination: TestRouteDestination.self, root: .home)) { subviews in
        let _ = {
          recorder.tag = subviews.first?.containerValues.tag(for: TestTabRoute.self)
          recorder.hasTag = subviews.first?.containerValues.hasTag(TestTabRoute.settings) ?? false
        }()
        Color.clear
      },
      until: { recorder.hasTag }
    )
    #expect(recorder.hasTag, "no .settings tag; tag = \(String(describing: recorder.tag))")
  }

  @available(macOS 15, *)
  @Test
  func givenCustomContentInitializer_whenReadingContainerValues_thenTabTagIsApplied() {
    let recorder = Recorder()
    render(
      Group(subviews: RoutingView(tab: TestTabRoute.settings, destination: TestRouteDestination.self, root: .home) {
        Text("custom")
      }) { subviews in
        let _ = {
          recorder.tag = subviews.first?.containerValues.tag(for: TestTabRoute.self)
          recorder.hasTag = subviews.first?.containerValues.hasTag(TestTabRoute.settings) ?? false
        }()
        Color.clear
      },
      until: { recorder.hasTag }
    )
    #expect(recorder.hasTag, "no .settings tag; tag = \(String(describing: recorder.tag))")
  }
}
#endif
