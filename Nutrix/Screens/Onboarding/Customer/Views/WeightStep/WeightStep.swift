//
//  WeightStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct WeightStep: View {
	var model: OnboardingCustomerStore
	
	var body: some View {
		let heightM = model.height / 100
		let bmi = (model.weight / (heightM * heightM))
		
		VStack(spacing: 24) {
			Ruler(
				value: Binding(
					get: { model.weight },
					set: {
						model.weight = $0
						let hm = model.height / 100
						model.bmi = (model.weight / (hm * hm)).rounded(to: 1)
					}
				),
				min: 35,
				max: 180,
				step: 0.5,
				unit: "kg",
				caption: "KILOGRAMS"
			)
			BMIRange(bmi: bmi)
		}
	}
}
