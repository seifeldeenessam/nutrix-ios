//
//  ErrorScreen.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct ErrorScreen: View {
	@Environment(AuthStore.self) private var auth

	var body: some View {
		ZStack {
			Colors.background.ignoresSafeArea()

			VStack(spacing: 24) {
				HStack(spacing: 12) {
					Image(systemName: "ladybug")
						.font(.system(size: 32))
						.foregroundStyle(Colors.text)
					Text("An error occurred. Please try again later.")
						.font(.manrope(.regular, size: 16))
						.foregroundStyle(Colors.textSecondary)
						.frame(maxWidth: 192)
				}

				NxButton(size: .sm, label: "Logout") {
					auth.clearSession()
				}
			}
		}
	}
}
