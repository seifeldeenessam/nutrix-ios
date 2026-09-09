//
//  OnboardingIntroHeader.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct OnboardingIntroHeader: View {
	var body: some View {
		HStack {
			Text("NUTRIX")
				.font(.manrope(.extrabold, size: 20))
				.foregroundStyle(Colors.background)
			Spacer()
			Text("V 1.0")
				.font(.manrope(.semibold, size: 10))
				.foregroundStyle(Colors.textMuted)
				.padding(.horizontal, 12)
				.padding(.vertical, 4)
				.overlay(Capsule().stroke(Colors.textMuted, lineWidth: 1))
		}
	}
}
