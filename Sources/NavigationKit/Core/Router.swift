//
//  Router.swift
//  NavigationKit
//
//  The navigation contract used by screens and coordinators. Depending on this
//  protocol instead of the concrete NavigationRouter keeps views and flows
//  testable with a mock.
//

import Foundation

/// The set of navigation actions a screen or coordinator can perform.
///
/// The concrete engine is `NavigationRouter`, but screens should hold `any
/// Router` so they can be unit tested against a mock implementation.
///
/// All methods are annotated `@MainActor` because they touch UIKit and must run
/// on the main thread.
@MainActor
public protocol Router: AnyObject {

    /// Pushes a route onto the current navigation stack.
    func push<R: RouteView>(_ route: R, animated: Bool)

    /// Presents a route modally, on top of the current screen.
    ///
    /// - Parameters:
    ///   - route: The destination to show.
    ///   - style: How the modal appears. See `PresentationStyle`.
    ///   - wrapInNavigation: When `true` the presented route is placed inside a
    ///     fresh navigation stack, so the presented flow can push its own
    ///     screens and gets its own child router. When `false` the route is
    ///     shown on its own with no navigation bar.
    ///   - animated: Whether to animate the transition.
    ///   - completion: Called after the presentation finishes.
    func present<R: RouteView>(
        _ route: R,
        style: PresentationStyle,
        wrapInNavigation: Bool,
        animated: Bool,
        completion: (() -> Void)?
    )

    /// Replaces the whole current stack with a single route. Use this for
    /// "root view replacement" such as moving from a login flow to the main
    /// app, or resetting a tab to its first screen.
    func setRoot<R: RouteView>(_ route: R, animated: Bool)

    /// Pops the top screen off the current stack.
    func pop(animated: Bool)

    /// Pops every screen back to the first screen in the current stack.
    func popToRoot(animated: Bool)

    /// Dismisses a modal presentation. Call this on the router of the presented
    /// flow to close it.
    func dismiss(animated: Bool, completion: (() -> Void)?)
}

// MARK: - Convenience overloads

/// These overloads give short call sites such as `router.push(.detail)`.
///
/// Protocol requirements in Swift cannot carry default argument values, and a
/// protocol-extension method whose signature exactly matches a requirement is
/// treated as a default implementation rather than an extra overload. To avoid
/// both problems each convenience method below has a *distinct* signature: it
/// drops trailing parameters and forwards to the full requirement. The full
/// forms (with `animated`, `completion`, and so on) call the requirement
/// directly.
public extension Router {

    /// Pushes a route with the default animation.
    func push<R: RouteView>(_ route: R) {
        push(route, animated: true)
    }

    /// Presents a route with the default animation and no completion handler.
    func present<R: RouteView>(
        _ route: R,
        style: PresentationStyle = .sheet,
        wrapInNavigation: Bool = true
    ) {
        present(
            route,
            style: style,
            wrapInNavigation: wrapInNavigation,
            animated: true,
            completion: nil
        )
    }

    /// Replaces the stack root without animation.
    func setRoot<R: RouteView>(_ route: R) {
        setRoot(route, animated: false)
    }

    /// Pops the top screen with the default animation.
    func pop() {
        pop(animated: true)
    }

    /// Pops to the first screen with the default animation.
    func popToRoot() {
        popToRoot(animated: true)
    }

    /// Dismisses a modal with the default animation and no completion handler.
    func dismiss() {
        dismiss(animated: true, completion: nil)
    }

    /// Dismisses a modal with no completion handler.
    func dismiss(animated: Bool) {
        dismiss(animated: animated, completion: nil)
    }
}
