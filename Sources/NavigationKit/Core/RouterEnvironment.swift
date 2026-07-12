//
//  RouterEnvironment.swift
//  NavigationKit
//
//  Optional SwiftUI environment access to the current router. Passing the
//  router explicitly through `makeView` is the recommended path, but some teams
//  prefer reading it from the environment inside deeply nested views. This makes
//  that possible without extra setup.
//

import SwiftUI

private struct RouterEnvironmentKey: EnvironmentKey {
    // No sensible default router exists, so the default is nil. Reading it before
    // it is set returns nil rather than crashing.
    static let defaultValue: (any Router)? = nil
}

public extension EnvironmentValues {

    /// The router for the current navigation stack, if one was injected.
    ///
    /// Read it with `@Environment(\.router) var router`. It is optional because
    /// a view could in theory be shown outside a NavigationKit stack.
    var router: (any Router)? {
        get { self[RouterEnvironmentKey.self] }
        set { self[RouterEnvironmentKey.self] = newValue }
    }
}

public extension View {

    /// Injects a router into the environment for this view and its children.
    func router(_ router: any Router) -> some View {
        environment(\.router, router)
    }
}
