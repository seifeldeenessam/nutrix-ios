//
//  HeightStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct HeightStep: View {
	var model: OnboardingCustomerStore

	var body: some View {
		Ruler(
			value: Binding(get: { model.height }, set: { model.height = $0 }),
			min: 120,
			max: 220,
			step: 1,
			unit: "cm",
			caption: "CENTIMETERS"
		)
	}
}
