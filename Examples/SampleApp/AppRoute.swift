//
//  AppRoute.swift
//  SampleApp
//
//  The app's single, type-safe list of destinations. Every screen the app can
//  navigate to is one case here, and each case builds its own SwiftUI view.
//

import SwiftUI
import NavigationKit

enum AppRoute: RouteView {
    case login(session: AppSession)
    case home(session: AppSession)
    case productDetail(id: String)
    case settings
    case profile

    @ViewBuilder
    func makeView(router: any Router) -> some View {
        switch self {
        case .login(let session):
            LoginView(session: session)

        case .home(let session):
            HomeView(router: router, session: session)

        case .productDetail(let id):
            ProductDetailView(router: router, productID: id)

        case .settings:
            SettingsView(router: router)

        case .profile:
            ProfileView()
        }
    }
}
