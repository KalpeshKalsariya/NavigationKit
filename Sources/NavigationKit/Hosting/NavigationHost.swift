//
//  NavigationHost.swift
//  NavigationKit
//
//  The bridge that lets a SwiftUI app embed a NavigationKit stack. It builds the
//  underlying UINavigationController and hands it to SwiftUI.
//

#if canImport(UIKit)
import SwiftUI
import UIKit

/// A SwiftUI view that hosts a NavigationKit navigation stack.
///
/// Place it at the top of a `WindowGroup`, inside a tab, or inside any SwiftUI
/// container. It creates the engine, sets the starting route, and shows the
/// resulting navigation controller.
///
/// Simple use:
/// ```swift
/// WindowGroup {
///     NavigationHost(root: AppRoute.home)
/// }
/// ```
///
/// If you need to keep a reference to the router (for example to handle deep
/// links coming from `onOpenURL`), create the router yourself and pass it in:
/// ```swift
/// @StateObject private var router = NavigationRouter()
///
/// var body: some Scene {
///     WindowGroup {
///         NavigationHost(root: AppRoute.home, router: router)
///             .ignoresSafeArea()
///             .onOpenURL { url in
///                 if let link = DeepLink(url: url) {
///                     MyDeepLinkHandler().handle(link, router: router)
///                 }
///             }
///     }
/// }
/// ```
public struct NavigationHost<Root: RouteView>: UIViewControllerRepresentable {

    private let root: Root
    private let providedRouter: NavigationRouter?
    private let configure: ((NavigationRouter) -> Void)?

    /// Creates a host.
    ///
    /// - Parameters:
    ///   - root: The first route shown in the stack.
    ///   - router: An optional router to use. Pass one when you need to keep a
    ///     reference. When omitted a fresh router is created for you.
    ///   - configure: An optional hook to set up the navigation controller
    ///     (delegate, bar appearance, and so on) before the root is shown.
    public init(
        root: Root,
        router: NavigationRouter? = nil,
        configure: ((NavigationRouter) -> Void)? = nil
    ) {
        self.root = root
        self.providedRouter = router
        self.configure = configure
    }

    public func makeUIViewController(context: Context) -> UINavigationController {
        let router = providedRouter ?? NavigationRouter()
        configure?(router)
        router.setRoot(root, animated: false)
        return router.navigationController
    }

    public func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // The stack is driven imperatively through the router, so there is
        // nothing to sync from SwiftUI state here.
    }
}
#endif
