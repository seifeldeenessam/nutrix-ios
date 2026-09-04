//
//  RootView.swift
//  Nutrix
//
//  The app router. Mirrors apps/mobile/src/app/index.tsx (boot gate) plus the
//  post-verify redirect logic: session + customer profile → main tabs;
//  session without a customer profile → customer onboarding; no session →
//  onboarding intro/auth.
//

import SwiftUI

struct RootView: View {
    @Environment(AuthStore.self) private var auth
    @State private var bootError = false

    var body: some View {
        Group {
            if !auth.isAuthenticated {
                OnboardingFlow()
            } else if let user = auth.user {
                destination(for: user)
            } else if bootError {
                ErrorView()
            } else {
                LoadingOverlay().task { await boot() }
            }
        }
    }

    @ViewBuilder
    private func destination(for user: User) -> some View {
        if user.role == .customer {
            if user.customer != nil {
                MainTabsView()
            } else {
                CustomerOnboardingScreen()
            }
        } else {
            ErrorView()
        }
    }

    /// Authenticated but no cached user — resolve it (stands in for GET /users).
    private func boot() async {
        do {
            let user = try await UserService().get()
            if let user {
                auth.setUser(user)
            } else {
                bootError = true
            }
        } catch {
            bootError = true
        }
    }
}
