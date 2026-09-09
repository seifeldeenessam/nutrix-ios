//
//  OnboardingIntroTagline.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct OnboardingIntroTagline: View {
	var body: some View {
		VStack(alignment: .leading, spacing: 16) {
			Text("WELCOME TO NUTRIX")
				.font(.manrope(.extrabold, size: 12))
				.tracking(2)
				.foregroundStyle(Colors.textMuted)

			VStack(alignment: .leading, spacing: 0) {
				Text("IT'S")
				Text("TIME TO")
				Text("CHANGE")
					.foregroundStyle(Colors.text)
					.padding(.horizontal, 8)
					.background(Colors.background)
			}
			.font(.manrope(.extrabold, size: 40))
			.foregroundStyle(Colors.white)

			Text(
				"Track every meal, every set, every step. Your daily plan, built for the work you put in."
			)
			.font(.manrope(.regular, size: 14))
			.foregroundStyle(Colors.gray)
		}
	}
}
