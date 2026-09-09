//
//  GenderStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct GenderStep: View {
	var model: OnboardingCustomerStore
	
	var body: some View {
		HStack(spacing: 12) {
			ForEach([CustomerGender.male, .female], id: \.self) { g in
				let selected = model.gender == g
				Button {
					model.gender = g
				} label: {
					VStack(spacing: 8) {
						Image(systemName: g == .male ? "figure.stand" : "figure.stand.dress")
							.font(.system(size: 60))
							.foregroundStyle(selected ? Colors.white : Colors.grayLight)
						Text(g == .male ? "Male" : "Female")
							.font(.manrope(.bold, size: 20))
							.foregroundStyle(selected ? Colors.white : Colors.textSecondary)
					}
					.frame(maxWidth: .infinity)
					.frame(height: 220)
					.background(selected ? Colors.surfaceDark : Colors.white)
					.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
					.overlay {
						if !selected {
							RoundedRectangle(cornerRadius: 12, style: .continuous)
								.stroke(Colors.grayLight, lineWidth: 1)
						}
					}
				}
				.buttonStyle(NxPressStyle())
			}
		}
	}
}
