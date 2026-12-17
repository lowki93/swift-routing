#if os(macOS)
import AppKit
import SwiftUI
@testable import SwiftRouting

/// Collects what a hosted view tree evaluated.
@MainActor
final class RenderRecorder {
  var rendered: [String] = []
  var hasTag = false
  var tag: TestTabRoute?
}

/// Records its name each time its body is evaluated.
struct RenderProbe: View {
  let name: String
  let recorder: RenderRecorder

  var body: some View {
    recorder.rendered.append(name)
    return Text(name)
  }
}

/// Reads the tab tag carried by the first subview of `content` through container values.
@available(macOS 15, *)
struct TagReader<Content: View>: View {
  let expected: TestTabRoute
  let recorder: RenderRecorder
  let content: Content

  var body: some View {
    Group(subviews: content) { subviews in
      let _ = {
        recorder.tag = subviews.first?.containerValues.tag(for: TestTabRoute.self)
        recorder.hasTag = subviews.first?.containerValues.hasTag(expected) ?? false
      }()
      Color.clear
    }
  }
}

/// Hosts the view and lays it out synchronously, then lets the run loop settle
/// in small steps until `condition` holds (bounded by `timeout`).
@MainActor
func render(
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
#endif
