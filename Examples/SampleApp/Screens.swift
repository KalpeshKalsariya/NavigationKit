//
//  Screens.swift
//  SampleApp
//
//  The sample screens. Each one holds the router it was given and uses it to
//  drive navigation. Together they show every supported pattern:
//  push, sheet, full-screen, stack-root replacement, and dismiss.
//

import SwiftUI
import NavigationKit

// MARK: - Login

struct LoginView: View {
    let session: AppSession

    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome")
                .font(.largeTitle)
            Button("Sign In") {
                // Flips app-level state, which swaps the whole window root to
                // the main app. See SampleApp.swift.
                session.signIn()
            }
        }
        .navigationTitle("Login")
    }
}

// MARK: - Home

struct HomeView: View {
    let router: any Router
    let session: AppSession

    var body: some View {
        List {
            Section(header: Text("Push navigation")) {
                Button("Open product 42") {
                    router.push(AppRoute.productDetail(id: "42"))
                }
            }

            Section(header: Text("Modal presentation")) {
                Button("Present settings as a sheet") {
                    router.present(AppRoute.settings, style: .sheet)
                }
                Button("Present profile full screen") {
                    router.present(AppRoute.profile, style: .fullScreen)
                }
            }

            Section(header: Text("Account")) {
                Button("Sign out") {
                    session.signOut()
                }
                .foregroundColor(.red)
            }
        }
        .navigationTitle("Home")
    }
}

// MARK: - Product detail (pushed)

struct ProductDetailView: View {
    let router: any Router
    let productID: String

    var body: some View {
        VStack(spacing: 20) {
            Text("Product \(productID)")
                .font(.title)

            Button("Push a related product") {
                let next = (Int(productID) ?? 0) + 1
                router.push(AppRoute.productDetail(id: "\(next)"))
            }

            Button("Back to top of stack") {
                router.popToRoot()
            }
        }
        .padding()
        .navigationTitle("Detail")
    }
}

// MARK: - Settings (presented as a sheet, inside its own stack)

struct SettingsView: View {
    let router: any Router

    var body: some View {
        List {
            // Because this sheet was presented with wrapInNavigation (the
            // default), it has its own stack and can push further.
            Button("Open profile (push inside sheet)") {
                router.push(AppRoute.profile)
            }

            Button("Close") {
                router.dismiss()
            }
        }
        .navigationTitle("Settings")
    }
}

// MARK: - Profile

struct ProfileView: View {
    // Read the router from the environment instead of an init parameter, to show
    // that path also works.
    @Environment(\.router) private var router

    var body: some View {
        VStack(spacing: 20) {
            Text("Profile")
                .font(.title)

            Button("Close") {
                router?.dismiss()
            }
        }
        .padding()
        .navigationTitle("Profile")
    }
}
