//
//  AppDeepLinkHandler.swift
//  SampleApp
//
//  Maps incoming URLs to app routes. The package stays generic; this mapping
//  lives in the app where AppRoute is known.
//
//  Try it from Terminal with the simulator running:
//    xcrun simctl openurl booted "sampleapp://product/99"
//    xcrun simctl openurl booted "sampleapp://settings"
//

import Foundation
import NavigationKit

final class AppDeepLinkHandler: DeepLinkHandler {

    @MainActor
    @discardableResult
    func handle(_ deepLink: DeepLink, router: any Router) -> Bool {
        switch deepLink.host {
        case "product":
            guard let id = deepLink.pathComponent(at: 0) else { return false }
            router.push(AppRoute.productDetail(id: id))
            return true

        case "settings":
            router.present(AppRoute.settings, style: .sheet)
            return true

        case "profile":
            router.present(AppRoute.profile, style: .fullScreen)
            return true

        default:
            return false
        }
    }
}
