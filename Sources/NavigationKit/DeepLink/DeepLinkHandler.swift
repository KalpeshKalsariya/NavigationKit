//
//  DeepLinkHandler.swift
//  NavigationKit
//
//  The contract an app implements to turn a parsed DeepLink into real
//  navigation. The engine stays generic; the mapping from URL to route lives in
//  the app, where the route type is known.
//

import Foundation

/// Turns a `DeepLink` into navigation actions on a router.
///
/// Each app writes one conformer that maps its known URLs to its own routes.
/// The engine does not need to know the app's route type, which keeps the
/// package fully reusable.
///
/// Example:
/// ```swift
/// final class AppDeepLinkHandler: DeepLinkHandler {
///     @MainActor
///     func handle(_ deepLink: DeepLink, router: any Router) -> Bool {
///         switch deepLink.host {
///         case "home":
///             router.setRoot(AppRoute.home)
///             return true
///         case "product":
///             guard let id = deepLink.pathComponent(at: 0) else { return false }
///             router.push(AppRoute.detail(id: id))
///             return true
///         default:
///             return false
///         }
///     }
/// }
/// ```
@MainActor
public protocol DeepLinkHandler: AnyObject {

    /// Handles an incoming deep link.
    ///
    /// - Parameters:
    ///   - deepLink: The parsed URL.
    ///   - router: The router to navigate with.
    /// - Returns: `true` when the link was understood and handled, `false` when
    ///   it was not recognised so the caller can fall back or ignore it.
    @discardableResult
    func handle(_ deepLink: DeepLink, router: any Router) -> Bool
}
