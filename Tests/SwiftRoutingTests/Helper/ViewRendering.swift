#if os(macOS)
import AppKit
import SwiftUI
@testable import SwiftRouting

/// Collects what a hosted view tree evaluated.
@MainActor
final class RenderRecorder {
  var rendered: [String] = []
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
