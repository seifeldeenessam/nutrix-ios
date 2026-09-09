//
//  OnboardingScreen.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

enum AuthRoute: Hashable {
	case initiate
	case verify(verificationId: String, email: String)
}

struct OnboardingScreen: View {
	@State private var path: [AuthRoute] = []

	var body: some View {
		NavigationStack(path: $path) {
			OnboardingIntro(path: $path)
				.navigationDestination(for: AuthRoute.self) { route in
					switch route {
					case .initiate:
						InitiateScreen(path: $path)
					case .verify(let verificationId, let email):
						VerifyScreen(path: $path, verificationId: verificationId, email: email)
					}
				}
		}
	}
}
