//
//  CoordinatorTests.swift
//  NavigationKitTests
//
//  Shows how a coordinator's flow logic is tested against a MockRouter with no
//  UIKit involved.
//

import XCTest
@testable import NavigationKit

@MainActor
final class CoordinatorTests: XCTestCase {

    /// A small coordinator under test.
    final class SampleCoordinator: Coordinator {
        let router: any Router
        var childCoordinators: [any Coordinator] = []

        init(router: any Router) {
            self.router = router
        }

        func start() {
            router.setRoot(TestRoute.home)
        }

        func openDetail(id: String) {
            router.push(TestRoute.detail(id: id))
        }
    }

    func testStartSetsRoot() {
        let mock = MockRouter()
        let coordinator = SampleCoordinator(router: mock)

        coordinator.start()

        XCTAssertEqual(mock.actions, [.setRoot("home")])
    }

    func testOpenDetailPushesRoute() {
        let mock = MockRouter()
        let coordinator = SampleCoordinator(router: mock)

        coordinator.start()
        coordinator.openDetail(id: "42")

        XCTAssertEqual(
            mock.actions,
            [.setRoot("home"), .push("detail(id: \"42\")")]
        )
    }

    func testChildCoordinatorLifecycle() {
        let mock = MockRouter()
        let parent = SampleCoordinator(router: mock)
        let child = SampleCoordinator(router: mock)

        parent.addChild(child)
        XCTAssertEqual(parent.childCoordinators.count, 1)

        parent.removeChild(child)
        XCTAssertTrue(parent.childCoordinators.isEmpty)
    }

    func testPresentRecordsStyleAndWrap() {
        let mock = MockRouter()
        mock.present(TestRoute.settings, style: .fullScreen, wrapInNavigation: false)

        XCTAssertEqual(
            mock.actions,
            [.present("settings", .fullScreen, wrapInNavigation: false)]
        )
    }
}
