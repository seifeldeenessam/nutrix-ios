//
//  SummaryStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

private let activityLabels: [CustomerActivityLevel: String] = [
	.sedentary: "Sedentary",
	.lightlyActive: "Light",
	.moderatelyActive: "Moderate",
	.veryActive: "Very Active",
]

struct SummaryStep: View {
	var model: OnboardingCustomerStore
	var loading: Bool
	var error: String?
	var onSubmit: () -> Void

	private var stats: [(String, String)] {
		let age = Calendar.current.dateComponents([.year], from: model.birthdate, to: Date()).year ?? 0
		return [
			("Gender", model.gender == .male ? "Male" : "Female"),
			("Age", "\(age) yrs"),
			("Height", "\(Int(model.height)) cm"),
			("Weight", String(format: "%.1f kg", model.weight)),
			("BMI", String(format: "%.1f", model.bmi)),
			("Activity", activityLabels[model.activityLevel] ?? "—"),
		]
	}

	private let targets: [(String, String)] = [
		("Target weight", "75 kg"),
		("Calories", "2000 kcal"),
		("Protein", "200 gm"),
		("Fats", "50 gm"),
		("Carbs", "200 gm"),
	]

	var body: some View {
		VStack(spacing: 0) {
			ScrollView {
				VStack(spacing: 8) {
					ForEach(stats, id: \.0) { row in statRow(row) }
					Divider().padding(.vertical, 16)
					ForEach(targets, id: \.0) { row in statRow(row) }

					if let error {
						NxText(error, variant: .caption, color: .error)
							.padding(.top, 8)
					}
				}
				.padding(.horizontal, 16)
				.padding(.top, 32)
			}

			NxButton(
				variant: .tinted,
				label: "Finish setup",
				endIcon: "arrow.right",
				loading: loading,
				fullWidth: true,
				action: onSubmit
			)
			.padding(.top, 16)
		}
		.background(Colors.surfaceDark)
		.clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
	}

	private func statRow(_ row: (String, String)) -> some View {
		HStack {
			NxText(row.0, variant: .bodySm, color: .muted)
			Spacer()
			NxText(row.1, variant: .bodySm, color: .inverse, weight: .semibold)
		}
	}
}
