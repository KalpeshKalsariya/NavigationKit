//
//  NavigationRouterTests.swift
//  NavigationKitTests
//
//  Exercises the real UIKit-backed engine. These only run where UIKit exists,
//  so run them on an iOS simulator, not on the macOS command line.
//

#if canImport(UIKit)
import XCTest
import UIKit
@testable import NavigationKit

@MainActor
final class NavigationRouterTests: XCTestCase {

    func testSetRootReplacesStackWithSingleScreen() {
        let router = NavigationRouter()

        router.setRoot(TestRoute.home)

        XCTAssertEqual(router.navigationController.viewControllers.count, 1)
    }

    func testPushGrowsTheStack() {
        let router = NavigationRouter()
        router.setRoot(TestRoute.home)

        router.push(TestRoute.detail(id: "42"), animated: false)

        XCTAssertEqual(router.navigationController.viewControllers.count, 2)
    }

    func testPopShrinksTheStack() {
        let router = NavigationRouter()
        router.setRoot(TestRoute.home)
        router.push(TestRoute.detail(id: "42"), animated: false)

        router.pop(animated: false)

        XCTAssertEqual(router.navigationController.viewControllers.count, 1)
    }

    func testPopToRootLeavesOneScreen() {
        let router = NavigationRouter()
        router.setRoot(TestRoute.home)
        router.push(TestRoute.detail(id: "1"), animated: false)
        router.push(TestRoute.detail(id: "2"), animated: false)

        router.popToRoot(animated: false)

        XCTAssertEqual(router.navigationController.viewControllers.count, 1)
    }
}
#endif
