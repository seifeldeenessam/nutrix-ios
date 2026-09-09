//
//  BirthdateStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct BirthdateStep: View {
	var model: OnboardingCustomerStore
	
	private var minDate: Date { Calendar.current.date(byAdding: .year, value: -90, to: Date()) ?? Date() }
	private var maxDate: Date { Calendar.current.date(byAdding: .year, value: -13, to: Date()) ?? Date() }
	
	var body: some View {
		VStack(spacing: 32) {
			DatePicker(
				"",
				selection: Binding(get: { model.birthdate }, set: { model.birthdate = $0 }),
				in: minDate...maxDate,
				displayedComponents: .date
			)
			.datePickerStyle(.wheel)
			.labelsHidden()
			.colorScheme(.light)
			
			let age = Calendar.current.dateComponents([.year], from: model.birthdate, to: Date()).year ?? 0
			NxText("You are \(age) years old", variant: .bodySm, weight: .semibold)
		}
	}
}
