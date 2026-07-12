//
//  RouteView.swift
//  NavigationKit
//
//  The contract every app route must follow so the engine can build a screen
//  from it.
//

import SwiftUI

/// A destination the navigation engine can display.
///
/// Each application defines its own route type, normally an `enum`, and returns
/// the SwiftUI view for every case. The engine wraps the returned view in a
/// `UIHostingController` and pushes or presents it. This keeps the app in full
/// control of its screens while the engine only cares about "give me a view".
///
/// Example:
/// ```swift
/// enum AppRoute: RouteView {
///     case home
///     case detail(id: String)
///
///     @ViewBuilder
///     func makeView(router: any Router) -> some View {
///         switch self {
///         case .home:
///             HomeView(router: router)
///         case .detail(let id):
///             DetailView(id: id, router: router)
///         }
///     }
/// }
/// ```
///
/// The `router` handed to `makeView` lets a screen trigger further navigation,
/// for example pushing the next screen when a button is tapped. Because the
/// parameter is the `Router` protocol and not a concrete class, screens stay
/// easy to test with a mock router.
public protocol RouteView {

    /// The concrete SwiftUI view type produced for this route. When you use a
    /// `switch` inside a `@ViewBuilder` method this is inferred for you, so you
    /// normally never write it by hand.
    associatedtype Body: View

    /// Builds the SwiftUI view for this route.
    ///
    /// - Parameter router: The router that owns the stack this view will live
    ///   in. Store it in your view to drive later navigation.
    /// - Returns: The view to display for this route.
    @MainActor @ViewBuilder
    func makeView(router: any Router) -> Body
}
