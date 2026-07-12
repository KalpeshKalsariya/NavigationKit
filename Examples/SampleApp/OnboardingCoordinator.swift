//
//  OnboardingCoordinator.swift
//  SampleApp
//
//  An example coordinator. A coordinator is optional: simple screens can call
//  the router directly. Use one when a flow has several steps and you want the
//  "what comes next" decision in one place instead of spread across views.
//

import Foundation
import NavigationKit

@MainActor
final class OnboardingCoordinator: Coordinator {

    let router: any Router
    var childCoordinators: [any Coordinator] = []

    private let onFinished: () -> Void

    init(router: any Router, onFinished: @escaping () -> Void) {
        self.router = router
        self.onFinished = onFinished
    }

    func start() {
        // Show the first onboarding screen as the stack root.
        router.setRoot(AppRoute.profile)
    }

    func goToNextStep() {
        router.push(AppRoute.settings)
    }

    func finish() {
        onFinished()
    }
}
