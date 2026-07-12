//
//  TestRoute.swift
//  NavigationKitTests
//
//  A tiny route type used across the tests.
//

import SwiftUI
@testable import NavigationKit

enum TestRoute: RouteView {
    case home
    case detail(id: String)
    case settings

    @ViewBuilder
    func makeView(router: any Router) -> some View {
        switch self {
        case .home:
            Text("Home")
        case .detail(let id):
            Text("Detail \(id)")
        case .settings:
            Text("Settings")
        }
    }
}
