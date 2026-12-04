//
//  RouterPresentModifier.swift
//  swift-routing
//
//  Created by Kévin Budain on 11/6/25.
//

import Combine
import SwiftUI

/// Which presentations a ``SwiftUICore/View/routerPresent(scope:perform:)`` closure is called for.
public enum RouterPresentScope: Sendable, Equatable {
  /// Every sheet or cover presented or dismissed anywhere in the router tree.
  ///
  /// A router and the routers it presents share one presentation signal, so this includes
  /// modals presented by other routers of the tree (a presented child, another tab, ...).
  case tree

  /// Only the modals presented by the router of the view the modifier is attached to.
  ///
  /// That router is the one read from the environment (`@Environment(\.router)`). A modal
  /// presented by another router of the tree, such as the nested sheet of a modal this router
  /// presented, is ignored. Screens pushed on a router share it, so their modals count.
  ///
  /// - Important: `RoutingView` and `RoutingSplitView` inject their router into their content
  ///   only. Attached to the container itself, the modifier reads the parent's router and does not
  ///   fire for the container's own sheets. Attach it inside the content instead.
  case own
}

/// A view modifier that observes presentation state changes in the router.
///
/// `RouterPresentModifier` listens for sheet and cover presentation events,
/// notifying you when a modal is presented or dismissed.
///
/// ## Overview
///
/// Use this modifier (via the `routerPresent(perform:)` view extension) to react
/// to presentation changes, such as updating UI state or tracking analytics.
///
/// ```swift
/// struct ContentView: View {
///   @State private var isModalPresented = false
///
///   var body: some View {
///     MainContent()
///       .routerPresent { isPresented, router in
///         isModalPresented = isPresented
///         print("Modal \(isPresented ? "presented" : "dismissed") from \(router)")
///       }
///   }
/// }
/// ```
struct RouterPresentModifier: ViewModifier {

  @Environment(\.router) private var router: Router
  let scope: RouterPresentScope
  let perform: (Bool, BaseRouter) -> Void

  func body(content: Content) -> some View {
    content.onReceive(Self.events(of: router, scope: scope), perform: perform)
  }

  static func events(of router: Router, scope: RouterPresentScope) -> AnyPublisher<(Bool, BaseRouter), Never> {
    switch scope {
    case .tree:
      return router.present.eraseToAnyPublisher()
    case .own:
      return router.present.filter { $0.1 === router }.eraseToAnyPublisher()
    }
  }
}

public extension View {
  /// Observes presentation state changes (sheet/cover) anywhere in the router tree.
  ///
  /// The closure is called whenever a modal (sheet or cover) is presented or dismissed by
  /// any router of the tree this view belongs to, not only by the current router: a router and
  /// the routers it presents share one presentation signal. Use
  /// ``routerPresent(scope:perform:)`` with ``RouterPresentScope/own`` to be called only for the
  /// modals presented by the current router.
  ///
  /// ## Example
  ///
  /// ```swift
  /// .routerPresent { isPresented, router in
  ///   if isPresented {
  ///     analytics.track("modal_opened")
  ///   } else {
  ///     analytics.track("modal_closed")
  ///   }
  /// }
  /// ```
  ///
  /// - Parameter perform: A closure called when presentation state changes.
  ///   - `isPresented`: `true` when a modal is presented, `false` when dismissed.
  ///   - `router`: The router that presented or dismissed the modal, which is not
  ///     necessarily the current router.
  /// - Returns: A view that observes presentation changes.
  func routerPresent(perform: @escaping (Bool, BaseRouter) -> Void) -> some View {
    routerPresent(scope: .tree, perform: perform)
  }

  /// Observes presentation state changes (sheet/cover), limited to the given scope.
  ///
  /// With ``RouterPresentScope/tree`` the closure is called for every modal presented or
  /// dismissed anywhere in the router tree, like ``routerPresent(perform:)``. With
  /// ``RouterPresentScope/own`` it is only called for the modals presented by the router of the
  /// current view (`@Environment(\.router)`).
  ///
  /// ## Example
  ///
  /// ```swift
  /// .routerPresent(scope: .own) { isPresented, _ in
  ///   isOwnModalPresented = isPresented
  /// }
  /// ```
  ///
  /// - Parameters:
  ///   - scope: Which presentations to be notified about.
  ///   - perform: A closure called when a presentation in the scope changes.
  ///     - `isPresented`: `true` when a modal is presented, `false` when dismissed.
  ///     - `router`: The router that presented or dismissed the modal.
  /// - Returns: A view that observes presentation changes.
  func routerPresent(
    scope: RouterPresentScope,
    perform: @escaping (Bool, BaseRouter) -> Void
  ) -> some View {
    self.modifier(RouterPresentModifier(scope: scope, perform: perform))
  }
}
