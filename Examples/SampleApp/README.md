# Sample App

These files show how to use NavigationKit in a real SwiftUI app. They are plain
source files. Add them to an iOS app target in Xcode to run the sample.

## What it demonstrates

- Push navigation (Home to Product detail, and detail to detail).
- Sheet presentation with its own navigation stack (Settings, which can then
  push Profile).
- Full-screen presentation (Profile from Home).
- Dismiss from inside a modal, using both the passed router and the
  `@Environment(\.router)` router.
- Stack-root replacement inside a flow (`router.setRoot`).
- App-level root replacement for sign-in and sign-out.
- A coordinator (`OnboardingCoordinator`).
- Deep link handling (`AppDeepLinkHandler`).

## How to run it

1. In Xcode, create a new **iOS App** (SwiftUI lifecycle). Call it `SampleApp`.
2. Add the NavigationKit package to the app target:
   **File > Add Package Dependencies… > Add Local…** and pick the
   `NavigationKit` folder.
3. Delete the auto-generated `ContentView.swift` and the generated `App` struct.
4. Add these files to the target:
   - `SampleApp.swift`
   - `AppRoute.swift`
   - `Screens.swift`
   - `AppDeepLinkHandler.swift`
   - `OnboardingCoordinator.swift`
5. Build and run.

## Try deep links

With the app running in the simulator, open a URL from Terminal:

```bash
xcrun simctl openurl booted "sampleapp://product/99"
xcrun simctl openurl booted "sampleapp://settings"
xcrun simctl openurl booted "sampleapp://profile"
```

For these to reach the app, register the `sampleapp` URL scheme in the app
target: **Target > Info > URL Types**, set the URL Schemes field to `sampleapp`.

> Note: deep links arrive through `onOpenURL`, which fires on the main app view.
> The sample wires this up in `SampleApp.swift` and routes through
> `AppDeepLinkHandler`.
