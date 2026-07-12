//
//  NavigationRouter.swift
//  NavigationKit
//
//  The concrete navigation engine. It is backed by a UINavigationController so
//  that push, modal, full-screen and root replacement all work the same way
//  from iOS 14 onward. SwiftUI views are wrapped in UIHostingController.
//

#if canImport(UIKit)
import UIKit
import SwiftUI

/// The default `Router` used across the app. It owns a `UINavigationController`
/// and turns routes into hosted SwiftUI screens.
///
/// A router represents one navigation stack. When you present a route wrapped in
/// its own navigation stack, a *child* router is created for that presented
/// stack and kept alive by its parent until it is dismissed. This mirrors the
/// coordinator idea: each stack has one owner.
///
/// The engine is an `ObservableObject`, so a screen can also hold it through the
/// SwiftUI environment if that suits your style, though passing it explicitly in
/// `makeView` is the recommended path.
@MainActor
public final class NavigationRouter: ObservableObject, Router {

    /// The underlying navigation controller. You normally do not touch this, but
    /// it is exposed so you can set a delegate, tweak the navigation bar
    /// appearance, or embed it in a `UITabBarController`.
    public let navigationController: UINavigationController

    /// The router that presented this one, if any. `nil` for a root router.
    public private(set) weak var parent: NavigationRouter?

    /// Routers for flows this router has presented modally. Held strongly so the
    /// presented stack and its router stay alive until dismissal.
    private var children: [NavigationRouter] = []

    /// Creates a router around a navigation controller.
    ///
    /// - Parameter navigationController: The stack to drive. A fresh, empty
    ///   `UINavigationController` is used when you do not pass one.
    public init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
    }

    // MARK: - Push

    public func push<R: RouteView>(_ route: R, animated: Bool) {
        let host = hostingController(for: route)
        navigationController.pushViewController(host, animated: animated)
    }

    // MARK: - Present

    public func present<R: RouteView>(
        _ route: R,
        style: PresentationStyle,
        wrapInNavigation: Bool,
        animated: Bool,
        completion: (() -> Void)?
    ) {
        let controllerToPresent: UIViewController

        if wrapInNavigation {
            // Give the presented flow its own stack and its own child router so
            // it can push freely and dismiss itself later.
            let childNav = UINavigationController()
            let child = NavigationRouter(navigationController: childNav)
            child.parent = self
            children.append(child)
            child.setRoot(route, animated: false)
            controllerToPresent = childNav
        } else {
            controllerToPresent = hostingController(for: route)
        }

        controllerToPresent.modalPresentationStyle = style.modalPresentationStyle

        // Present from the top-most controller so stacked modals work.
        topPresentedController.present(
            controllerToPresent,
            animated: animated,
            completion: completion
        )
    }

    // MARK: - Root replacement

    public func setRoot<R: RouteView>(_ route: R, animated: Bool) {
        let host = hostingController(for: route)
        navigationController.setViewControllers([host], animated: animated)
    }

    // MARK: - Pop

    public func pop(animated: Bool) {
        navigationController.popViewController(animated: animated)
    }

    public func popToRoot(animated: Bool) {
        navigationController.popToRootViewController(animated: animated)
    }

    // MARK: - Dismiss

    public func dismiss(animated: Bool, completion: (() -> Void)?) {
        // Calling dismiss on a presented controller removes it, whether this
        // router is the one that was presented or the one that presented it.
        navigationController.dismiss(animated: animated) { [weak self] in
            self?.detachFromParent()
            completion?()
        }
    }

    // MARK: - Helpers

    /// Wraps a route's SwiftUI view in a hosting controller. The router is passed
    /// to `makeView` and also injected into the SwiftUI environment, so a screen
    /// can reach it either through its initialiser or through
    /// `@Environment(\.router)`.
    private func hostingController<R: RouteView>(for route: R) -> UIViewController {
        let view = route.makeView(router: self).router(self)
        return UIHostingController(rootView: view)
    }

    /// Walks up the modal chain to find the controller that should present the
    /// next modal, so presenting twice in a row stacks correctly.
    private var topPresentedController: UIViewController {
        var top: UIViewController = navigationController
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }

    /// Removes this router from its parent's list of children after dismissal.
    private func detachFromParent() {
        guard let parent = parent else { return }
        parent.children.removeAll { $0 === self }
        self.parent = nil
    }
}
#endif
