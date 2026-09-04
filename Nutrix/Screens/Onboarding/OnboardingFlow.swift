//
//  OnboardingFlow.swift
//  Nutrix
//
//  The unauthenticated navigation stack: intro → sign-up / sign-in → verify.
//  Mirrors the expo-router (onboarding) + (auth) groups.
//

import SwiftUI

enum AuthRoute: Hashable {
    case signUp
    case signIn
    case verify(verificationId: String, email: String, name: String?)
}

struct OnboardingFlow: View {
    @State private var path: [AuthRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            OnboardingIntroView(path: $path)
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
                    case .signUp:
                        SignUpView(path: $path)
                    case .signIn:
                        SignInView(path: $path)
                    case let .verify(verificationId, email, name):
                        VerifyView(path: $path, verificationId: verificationId, email: email, name: name)
                    }
                }
        }
    }
}
