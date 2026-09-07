//
//  OnboardingScreen.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

enum AuthRoute: Hashable {
    case signUp
    case signIn
    case verify(verificationId: String, email: String, name: String?)
}

struct OnboardingScreen: View {
    @State private var path: [AuthRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
			OnboardingIntro(path: $path)
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
						case .signUp:
							SignUpScreen(path: $path)
						case .signIn:
							SignInScreen(path: $path)
						case let .verify(verificationId, email, name):
							VerifyScreen(path: $path, verificationId: verificationId, email: email, name: name)
                    }
                }
        }
    }
}
