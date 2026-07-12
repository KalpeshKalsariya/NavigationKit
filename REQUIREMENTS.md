# NavigationKit — Requirements and Design Decisions

This document captures the requirements gathered for the shared navigation
package, the decisions taken, and how each requirement from the original brief
is met. Keep it with the package so future maintainers understand the "why".

---

## 1. Original objective

Build one common Swift Package Manager library that every iOS app in the
organization can use for navigation. It must remove duplicated navigation code,
give consistent behavior, and be easy to drop into any project.

---

## 2. Confirmed decisions

These were confirmed before design started.

| Topic | Decision | Reason |
| --- | --- | --- |
| Screen UI framework | SwiftUI only | Matches how the org's apps are written. |
| Minimum OS | iOS 14.0 | Stated floor in the brief. |
| Navigation engine | UIKit `UINavigationController` under the hood, screens wrapped in `UIHostingController` | SwiftUI `NavigationStack` is iOS 16+. UIKit gives reliable programmatic navigation from iOS 14. |
| Architecture | Router + Coordinator | Clean separation, scales across teams, testable. |
| Route definition | Type-safe `enum` conforming to `RouteView` | Compile-time safety and autocomplete, easy to map to deep links. |
| Delivery | Package + sample app + docs + tests | Ready to use across projects. |

---

## 3. Requirement-by-requirement coverage

| Requirement from the brief | How it is met |
| --- | --- |
| Reusable Swift Package for iOS 14+ | `Package.swift` sets `.iOS(.v14)`, single `NavigationKit` library product. |
| Navigation logic abstracted, app independent | The package holds only the engine and protocols. It has no knowledge of any app's screens. |
| Clean, scalable, modular navigation between screens | Router + Coordinator pattern; each feature defines its own routes. |
| Easy integration, minimal configuration | Add the package, define a route `enum`, wrap the root in `NavigationHost`. Three steps. |
| Flexible API for app-defined screens, routes, dependencies | `RouteView.makeView` lets each app build any SwiftUI view and inject its own dependencies. |
| Push navigation | `router.push(_:)` |
| Modal presentation | `router.present(_:style: .sheet)` |
| Full-screen presentation | `router.present(_:style: .fullScreen)` |
| Root view replacement | `router.setRoot(_:)` for a stack, plus app-level view switching for the window root. |
| Deep linking | `DeepLink` parser plus `DeepLinkHandler` protocol implemented per app. |
| Extensible without breaking existing code | New styles are new enum cases; new actions are new `Router` methods with default implementations. |
| Swift and iOS best practices, protocol-oriented, DI, testable | `Router`, `RouteView`, `Coordinator`, `DeepLinkHandler` are protocols; screens depend on `any Router`; a `MockRouter` is provided. |
| Minimize coupling between feature modules | Features share only the `Router` and `RouteView` contracts, not each other's types. |
| Documentation, usage examples, sample app | `README.md`, this file, inline doc comments, and `Examples/SampleApp`. |

---

## 4. Public surface

Types an app touches directly:

- `RouteView` — protocol each route `enum` conforms to.
- `Router` — protocol with push, present, setRoot, pop, popToRoot, dismiss.
- `NavigationRouter` — the concrete engine (create one only if you need a
  reference, for example for deep links).
- `NavigationHost` — SwiftUI view that embeds a stack.
- `PresentationStyle` — sheet, fullScreen, overCurrentContext.
- `Coordinator` — optional protocol for multi-step flows.
- `DeepLink` and `DeepLinkHandler` — deep link parsing and routing.
- `@Environment(\.router)` — optional environment access to the current router.

---

## 5. Assumptions

- Apps use SwiftUI for their screens. UIKit-only apps can still host the engine
  through `NavigationRouter.navigationController`, but that is not the target
  use case.
- Each app owns the mapping from deep link URL to route, since only the app
  knows its own route type.
- The window-level root swap (for example login to main app) is done at the
  SwiftUI level, which is the idiomatic approach and is shown in the sample.

---

## 6. Known limits and future work

- The engine is built for SwiftUI screens. A first-class UIKit route type could
  be added later without breaking SwiftUI users.
- `swift build` on a non-Apple host (for example Windows or Linux) will not
  compile the UIKit parts. Build and test through Xcode or an iOS simulator on
  macOS. UIKit code is guarded with `#if canImport(UIKit)` so the neutral parts
  (such as `DeepLink`) stay portable.
- Tab bar composition is possible today by placing several `NavigationHost`
  views inside a `TabView`. A dedicated tab helper could be added later.
