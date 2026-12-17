# Tab Navigation

Learn how to implement tab-based navigation with SwiftRouting.

## Overview

SwiftRouting provides first-class support for tab-based navigation through ``TabRoute``, ``TabRouter``, and ``RoutingTabView``.

## Defining Tabs

Create an enum conforming to ``TabRoute``:

```swift
enum HomeTab: TabRoute {
    case home
    case search
    case profile
    
    var name: String {
        switch self {
        case .home: "Home"
        case .search: "Search"
        case .profile: "Profile"
        }
    }
}
```

### Generating Tabs with @TabRoutable

With the opt-in `@TabRoutable` macro you don't write the `switch` by hand. This enum generates the same `name` as `HomeTab` above and adds the ``TabRoute`` conformance:

```swift
@TabRoutable(nameStyle: .capitalized)
enum HomeTab {
    case home
    case search
    case profile
}
```

See <doc:Macros#Tab-Routes> for the rules, compile-time errors and limits.

## Option 1: Using RoutingTabView

``RoutingTabView`` provides a `TabRouter` for programmatic tab control:

```swift
struct ContentView: View {
    @State private var selectedTab: HomeTab = .home
    
    var body: some View {
        RoutingTabView(tab: $selectedTab, destination: HomeRoute.self) { destination in
            RoutingView(tab: HomeTab.home, destination: destination, root: .home)
                .tabItem { Label("Home", systemImage: "house") }
                .tag(HomeTab.home)
            
            RoutingView(tab: HomeTab.search, destination: destination, root: .search)
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(HomeTab.search)
            
            RoutingView(tab: HomeTab.profile, destination: destination, root: .profile)
                .tabItem { Label("Profile", systemImage: "person") }
                .tag(HomeTab.profile)
        }
    }
}
```

> Important: Each `RoutingView(tab:)` inside `RoutingTabView` or `TabView(selection:)` needs `.tag(tab)` with the same tab value as its `tab:` argument. Without it, `TabView` cannot match the selection and falls back to the first tab, at launch and after a push.

## Option 2: Using Native TabView

For simpler cases, use SwiftUI's `TabView` with the `.tabToRoot` binding:

```swift
struct ContentView: View {
    @Environment(\.router) private var router
    @State private var selectedTab: HomeTab = .home
    
    var body: some View {
        TabView(selection: .tabToRoot(for: $selectedTab, in: router)) {
            RoutingView(tab: HomeTab.home, destination: HomeRoute.self, root: .home)
                .tabItem { Label("Home", systemImage: "house") }
                .tag(HomeTab.home)
            
            RoutingView(tab: HomeTab.search, destination: HomeRoute.self, root: .search)
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(HomeTab.search)
            
            RoutingView(tab: HomeTab.profile, destination: HomeRoute.self, root: .profile)
                .tabItem { Label("Profile", systemImage: "person") }
                .tag(HomeTab.profile)
        }
    }
}
```

The `.tabToRoot` binding automatically pops to root when the user taps the already-selected tab.

> Important:
> This native `TabView` approach does **not** provide a `TabRouter` in the environment.
> Use `RoutingTabView` when you need `@Environment(\.tabRouter)` and cross-tab programmatic actions.

## Using TabRouter

Access the ``TabRouter`` from the environment to navigate across tabs:

```swift
struct SomeView: View {
    @Environment(\.tabRouter) private var tabRouter
    
    var body: some View {
        Button("Go to Profile") {
            // Switch to profile tab and push a route
            tabRouter?.push(HomeRoute.settings, in: HomeTab.profile)
        }
    }
}
```

### App-Level Convenience Overloads (Optional)

If your app uses one main route enum with nested feature routes, you can add
`TabRouterModel` overloads to improve call-site ergonomics (for example using
`.profile(...)` directly at call sites).

```swift
public extension TabRouterModel {
    @_disfavoredOverload
    func push(_ homeRoute: HomeRoute) {
        push(homeRoute, in: nil)
    }

    @_disfavoredOverload
    func update(root homeRoute: HomeRoute) {
        update(root: homeRoute, in: nil)
    }
}
```

Before:

```swift
tabRouter.push(HomeRoute.profile, in: nil)
tabRouter.present(HomeRoute.settings, in: nil)
tabRouter.update(root: HomeRoute.home, in: nil)
```

After:

```swift
tabRouter.push(.profile)
tabRouter.present(.settings)
tabRouter.update(root: .home)
```

Use this pattern for your main route type only, to keep overload resolution predictable.

You can apply the same pattern for your main tab enum as well:

```swift
public extension TabRouterModel {
    @_disfavoredOverload
    func push(_ homeRoute: HomeRoute, in tab: HomeTab?) {
        push(homeRoute, in: tab as (any TabRoute)?)
    }

    @_disfavoredOverload
    func popToRoot(in tab: HomeTab?) {
        popToRoot(in: tab as (any TabRoute)?)
    }
}
```

Before:

```swift
tabRouter.push(HomeRoute.profile, in: HomeTab.profile)
tabRouter.popToRoot(in: HomeTab.profile)
```

After:

```swift
tabRouter.push(.profile, in: .profile)
tabRouter.popToRoot(in: .profile)
```

### TabRouter Methods

| Method | Description |
|--------|-------------|
| `change(tab:)` | Switch to a different tab |
| `push(_:in:)` | Push a route in a specific tab |
| `present(_:in:)` | Present a sheet in a specific tab |
| `cover(_:in:)` | Present a cover in a specific tab |
| `update(root:in:)` | Update the root of a specific tab |
| `popToRoot(in:)` | Pop to root in a specific tab |

> Note:
> For `update(root:in:)`, `push(_:in:)`, `present(_:in:)`, and `cover(_:in:)`:
> if you pass a non-`nil` tab, `TabRouter` switches to that tab first (equivalent to calling `change(tab:)`), then performs the navigation action.

### Navigating in Current Tab

Pass `nil` for the tab parameter to use the currently selected tab:

```swift
// Push in the current tab
tabRouter?.push(HomeRoute.detail(id: 42), in: nil)
```

## Reacting to Tab Reselection

Use the `onTabReselected(_:perform:)` modifier from any view inside a `RoutingTabView` to react to same-tab taps. The default `popToRoot` behavior always fires first; the handler is called after.

```swift
struct HomeView: View {
    @ScrollViewProxy var scrollProxy

    var body: some View {
        ScrollView {
            // ...
        }
        .onTabReselected(HomeTab.home) {
            scrollProxy.scrollTo("top", anchor: .top)
        }
    }
}
```

> Note:
> `onTabReselected(_:perform:)` works with both `RoutingTabView` and native `TabView + .tabToRoot`.
> The handler fires only when the reselected tab matches the tab you pass.

## Hiding the Tab Bar

To hide the tab bar when pushing views, override `hideTabBarOnPush`:

```swift
enum HomeTab: TabRoute {
    case home
    case immersive
    
    var name: String { /* ... */ }
    
    var hideTabBarOnPush: Bool {
        switch self {
        case .immersive: true
        default: false
        }
    }
}
```

> Tip: With `@TabRoutable`, mark the tabs that hide the tab bar with `@HideTabBarOnPush` and `hideTabBarOnPush` is generated for you. See <doc:Macros#Tab-Routes>.

## Deep Linking with Tabs

Tab deeplink handling is covered in <doc:Deeplinks>, including:
- ``TabDeeplinkHandler``
- ``TabDeeplink``
- How to execute tab deeplinks with `TabRouter`
