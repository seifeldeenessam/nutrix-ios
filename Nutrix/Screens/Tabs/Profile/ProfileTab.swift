//
//  ProfileTab.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct ProfileTab: View {
	@Environment(AuthStore.self) private var auth

	var body: some View {
		ZStack {
			Colors.background.ignoresSafeArea()

			VStack(spacing: 24) {
				NxButton(
					variant: .outlined,
					label: "Logout",
					action: { auth.clearSession() }
				)
			}
			.padding(.horizontal, 24)
		}
	}
}

#Preview {
	ProfileTab()
}
