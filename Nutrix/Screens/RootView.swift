//
//  RootView.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct RootView: View {
	@Environment(AuthStore.self) private var auth
	@State private var bootError = false

	var body: some View {
		Group {
			if !auth.isAuthenticated {
				OnboardingScreen()
			} else if let user = auth.user {
				destination(for: user)
			} else if bootError {
				ErrorScreen()
			} else {
				LoadingOverlay().task {
					await boot()
				}
			}
		}
	}

	@ViewBuilder
	private func destination(for user: User) -> some View {
		if user.role == .customer {
			if user.customer != nil {
				TabsScreen()
			} else {
				OnboardingCustomer()
			}
		} else {
			ErrorScreen()
		}
	}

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
