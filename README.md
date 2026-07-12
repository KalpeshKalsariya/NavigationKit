# NavigationKit

A shared Swift Package that gives every iOS app in the organization one common,
reusable navigation engine. It targets **iOS 14 and later** and works with
**SwiftUI** screens.

The goal is simple. Stop each project from writing its own navigation code.
Give every team the same clean API for moving between screens, so behavior is
consistent and there is a single place to fix and improve navigation.

---

## Why it is built this way

SwiftUI's own `NavigationStack` only exists on iOS 16 and later. Because this
package must support iOS 14, it uses a `UINavigationController` under the hood
and wraps each SwiftUI screen in a `UIHostingController`. You keep writing plain
SwiftUI views. The engine handles the stack. This gives reliable programmatic
push, modal, full-screen, and root-replacement behavior all the way back to
iOS 14, which pure SwiftUI cannot do well on that floor.

You never touch UIKit yourself. It stays inside the package.

---

## What you get

- **Router + Coordinator architecture.** A `Router` drives navigation. Optional
  `Coordinator` objects own multi-step flows.
- **Type-safe enum routes.** Each app lists its screens in one `enum`. No
  strings, full autocomplete, compile-time safety.
- **All common patterns.** Push, sheet, full-screen, over-context, stack-root
  replacement, pop, pop-to-root, and dismiss.
- **Deep linking.** A small URL parser plus a handler protocol your app fills in.
- **Testable.** Screens and coordinators depend on the `Router` protocol, so you
  can unit test navigation logic with a mock and no UIKit.
- **Low coupling.** The package knows nothing about your screens. Your app
  defines routes and dependencies and plugs them in.

---

## Requirements

- iOS 14.0+
- Swift 5.7+ (Xcode 14+)

---

## Install

### Xcode

1. In your app project, choose **File > Add Package Dependencies…**
2. Enter the package URL (or add it as a local package for now:
   **Add Local…** and pick the `NavigationKit` folder).
3. Add the **NavigationKit** library to your app target.

### Package.swift

```swift
dependencies: [
    .package(url: "https://your-git-host/NavigationKit.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["NavigationKit"]
    )
]
```

---

## Quick start

### 1. Define your routes

```swift
import SwiftUI
import NavigationKit

enum AppRoute: RouteView {
    case home
    case detail(id: String)
    case settings

    @ViewBuilder
    func makeView(router: any Router) -> some View {
        switch self {
        case .home:
            HomeView(router: router)
        case .detail(let id):
            DetailView(router: router, id: id)
        case .settings:
            SettingsView(router: router)
        }
    }
}
```

### 2. Host the stack

```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationHost(root: AppRoute.home)
                .ignoresSafeArea()
        }
    }
}
```

### 3. Navigate from a screen

```swift
struct HomeView: View {
    let router: any Router

    var body: some View {
        VStack {
            Button("Open detail") {
                router.push(AppRoute.detail(id: "42"))
            }
            Button("Open settings sheet") {
                router.present(AppRoute.settings, style: .sheet)
            }
        }
    }
}
```

That is the whole loop. Define routes, host the stack, call the router.

---

## The navigation API

All calls are on `any Router`, handed to each screen through `makeView` and also
available as `@Environment(\.router)`.

| Pattern | Call |
| --- | --- |
| Push onto the current stack | `router.push(AppRoute.detail(id: "42"))` |
| Present a sheet | `router.present(AppRoute.settings, style: .sheet)` |
| Present full screen | `router.present(AppRoute.player, style: .fullScreen)` |
| Present over current context | `router.present(AppRoute.popup, style: .overCurrentContext)` |
| Present without its own nav bar | `router.present(route, wrapInNavigation: false)` |
| Replace the stack root | `router.setRoot(AppRoute.home)` |
| Go back one screen | `router.pop()` |
| Go back to the first screen | `router.popToRoot()` |
| Close a modal | `router.dismiss()` |

By default a presented route is placed inside its own navigation stack, so it
can push further and gets its own child router. Set `wrapInNavigation: false`
when you want a single bare screen.

Every method also has a full form with `animated:` and, where useful,
`completion:` — for example `router.push(route, animated: false)` or
`router.dismiss(animated: true) { print("closed") }`.

---

## Coordinators (optional)

Use a coordinator when a flow has several steps and you want the "what comes
next" decision in one place.

```swift
@MainActor
final class CheckoutCoordinator: Coordinator {
    let router: any Router
    var childCoordinators: [any Coordinator] = []

    init(router: any Router) { self.router = router }

    func start() {
        router.setRoot(CheckoutRoute.cart)
    }

    func goToPayment() {
        router.push(CheckoutRoute.payment)
    }
}
```

Simple screens do not need a coordinator. Call the router directly.

---

## Deep linking

1. Write a handler that maps URLs to routes:

```swift
final class AppDeepLinkHandler: DeepLinkHandler {
    @MainActor
    func handle(_ deepLink: DeepLink, router: any Router) -> Bool {
        switch deepLink.host {
        case "detail":
            guard let id = deepLink.pathComponent(at: 0) else { return false }
            router.push(AppRoute.detail(id: id))
            return true
        default:
            return false
        }
    }
}
```

2. Feed URLs to it, keeping a reference to the router:

```swift
@StateObject private var router = NavigationRouter()
private let deepLinks = AppDeepLinkHandler()

var body: some Scene {
    WindowGroup {
        NavigationHost(root: AppRoute.home, router: router)
            .onOpenURL { url in
                if let link = DeepLink(url: url) {
                    deepLinks.handle(link, router: router)
                }
            }
    }
}
```

`DeepLink` splits a URL into `scheme`, `host`, `pathComponents`, and
`queryItems`, with helpers `pathComponent(at:)` and `queryValue(_:)`.

---

## Full "root replacement" at the app level

`router.setRoot` replaces the root of one stack. To swap the whole app between,
say, a login flow and the main app, switch at the SwiftUI level:

```swift
if session.isSignedIn {
    NavigationHost(root: AppRoute.home)
} else {
    NavigationHost(root: AppRoute.login)
}
```

The sample app shows this.

---

## Testing your navigation

Because screens depend on `any Router`, you can verify their logic with a mock:

```swift
let mock = MockRouter()
let coordinator = CheckoutCoordinator(router: mock)
coordinator.start()
XCTAssertEqual(mock.actions, [.setRoot("cart")])
```

See `Tests/NavigationKitTests` for a ready-made `MockRouter`, coordinator tests,
and deep link tests. The real UIKit engine is covered in
`NavigationRouterTests`, which runs on an iOS simulator.

---

## Sample app

A complete example lives in `Examples/SampleApp`. It shows push, sheet,
full-screen, sheet-with-its-own-stack, dismiss, sign-in root replacement, a
coordinator, and deep links. See `Examples/SampleApp/README.md` for how to run
it in Xcode.

---

## Project layout

```
NavigationKit/
├── Package.swift
├── README.md
├── REQUIREMENTS.md            # gathered requirements and design decisions
├── Sources/NavigationKit/
│   ├── Core/                  # Router, NavigationRouter, RouteView, styles
│   ├── Hosting/               # NavigationHost (SwiftUI entry point)
│   ├── Coordinator/           # Coordinator protocol
│   └── DeepLink/              # DeepLink model and handler protocol
├── Tests/NavigationKitTests/
└── Examples/SampleApp/        # drop-in sample screens
```

---

## Extending it

The package is built to grow without breaking apps:

- **New presentation styles** are added as new `PresentationStyle` cases.
- **New navigation actions** are added as new `Router` methods with default
  implementations, so existing conformers keep working.
- **New route types** are just new `enum`s in each app. The engine does not
  change.

---

## License

Add your organization's license here.
