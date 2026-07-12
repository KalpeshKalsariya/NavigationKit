//
//  Coordinator.swift
//  NavigationKit
//
//  The coordinator contract. A coordinator owns one feature flow and decides
//  which route comes next, keeping that decision out of the views themselves.
//

import Foundation

/// An object that owns and drives a single feature flow.
///
/// A coordinator holds the router for its stack, starts the flow, and can keep
/// child coordinators for sub-flows. Views ask the coordinator "what next"
/// instead of hard-coding the next screen, which keeps features loosely coupled.
///
/// Example:
/// ```swift
/// @MainActor
/// final class OnboardingCoordinator: Coordinator {
///     let router: any Router
///     var childCoordinators: [any Coordinator] = []
///
///     init(router: any Router) { self.router = router }
///
///     func start() {
///         router.setRoot(OnboardingRoute.welcome)
///     }
///
///     func finish() {
///         // hand control back to a parent coordinator
///     }
/// }
/// ```
@MainActor
public protocol Coordinator: AnyObject {

    /// The router this coordinator drives.
    var router: any Router { get }

    /// Sub-flow coordinators kept alive by this coordinator.
    var childCoordinators: [any Coordinator] { get set }

    /// Begins the flow, usually by setting or pushing its first route.
    func start()
}

public extension Coordinator {

    /// Adds a child coordinator and keeps it alive.
    func addChild(_ coordinator: any Coordinator) {
        childCoordinators.append(coordinator)
    }

    /// Removes a child coordinator once its flow is done, so it can be freed.
    func removeChild(_ coordinator: any Coordinator) {
        childCoordinators.removeAll { $0 === coordinator }
    }
}
