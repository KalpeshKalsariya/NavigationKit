//
//  MockRouter.swift
//  NavigationKitTests
//
//  A record-only router used to test screens and coordinators without any
//  UIKit. It proves the point of the Router protocol: navigation logic can be
//  verified in plain unit tests.
//

import Foundation
@testable import NavigationKit

@MainActor
final class MockRouter: Router {

    enum Action: Equatable {
        case push(String)
        case present(String, PresentationStyle, wrapInNavigation: Bool)
        case setRoot(String)
        case pop
        case popToRoot
        case dismiss
    }

    /// Every navigation call in the order it happened.
    private(set) var actions: [Action] = []

    func push<R: RouteView>(_ route: R, animated: Bool) {
        actions.append(.push(String(describing: route)))
    }

    func present<R: RouteView>(
        _ route: R,
        style: PresentationStyle,
        wrapInNavigation: Bool,
        animated: Bool,
        completion: (() -> Void)?
    ) {
        actions.append(.present(String(describing: route), style, wrapInNavigation: wrapInNavigation))
        completion?()
    }

    func setRoot<R: RouteView>(_ route: R, animated: Bool) {
        actions.append(.setRoot(String(describing: route)))
    }

    func pop(animated: Bool) {
        actions.append(.pop)
    }

    func popToRoot(animated: Bool) {
        actions.append(.popToRoot)
    }

    func dismiss(animated: Bool, completion: (() -> Void)?) {
        actions.append(.dismiss)
        completion?()
    }
}
