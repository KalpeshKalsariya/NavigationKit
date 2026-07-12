//
//  SampleApp.swift
//  SampleApp
//
//  App entry point. It switches its whole root between a login flow and the main
//  app based on sign-in state. This is the recommended way to do a full
//  "root view replacement" at the app level (as opposed to replacing the root of
//  one stack, which the router's setRoot does).
//

import SwiftUI
import NavigationKit

@main
struct SampleApp: App {

    @StateObject private var session = AppSession()

    // A router we keep a reference to, so deep links from onOpenURL can drive it.
    @StateObject private var mainRouter = NavigationRouter()

    private let deepLinkHandler = AppDeepLinkHandler()

    var body: some Scene {
        WindowGroup {
            Group {
                if session.isSignedIn {
                    NavigationHost(root: AppRoute.home(session: session), router: mainRouter)
                        .ignoresSafeArea()
                        .onOpenURL { url in
                            if let link = DeepLink(url: url) {
                                deepLinkHandler.handle(link, router: mainRouter)
                            }
                        }
                } else {
                    NavigationHost(root: AppRoute.login(session: session))
                        .ignoresSafeArea()
                }
            }
            .environmentObject(session)
        }
    }
}

/// A very small app-wide state holder for the sample.
final class AppSession: ObservableObject {
    @Published var isSignedIn: Bool = false

    func signIn() { isSignedIn = true }
    func signOut() { isSignedIn = false }
}
