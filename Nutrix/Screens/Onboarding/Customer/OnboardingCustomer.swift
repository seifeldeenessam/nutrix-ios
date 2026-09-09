//
//  OnboardingCustomer.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct OnboardingCustomer: View {
	@Environment(AuthStore.self) private var auth
	@State private var model = OnboardingCustomerStore()
	@State private var step = 0
	@State private var submitLoading = false
	@State private var submitError: String?

	private let totalSteps = 9

	var body: some View {
		OnboardingLayout(
			step: step,
			negativeAction: step == 0 ? .logout : .back,
			hideCTA: step == totalSteps - 1,
			onNext: goNext,
			onBack: goBack,
			onLogout: { auth.clearSession() }
		) {
			stepBody
		}
		.navigationBarBackButtonHidden()
		.toolbar(.hidden, for: .navigationBar)
	}

	@ViewBuilder
	private var stepBody: some View {
		switch step {
		case 0: NameStep(value: $model.name)
		case 1: GenderStep(model: model)
		case 2: BirthdateStep(model: model)
		case 3: HeightStep(model: model)
		case 4: WeightStep(model: model)
		case 5: ActivityStep(value: $model.activityLevel)
		case 6: GoalStep(value: $model.goal)
		case 7: LocationStep(model: model)
		default: SummaryStep(model: model, loading: submitLoading, error: submitError, onSubmit: handleSubmit)
		}
	}

	private func goNext() {
		if (step == 0 && model.name == "") {
			return
		}
		
		withAnimation(.easeOut(duration: 0.2)) {
			step = min(step + 1, totalSteps - 1)
		}
	}

	private func goBack() {
		withAnimation(.easeOut(duration: 0.2)) {
			step = max(step - 1, 0)
		}
	}

	private func handleSubmit() {
		guard let user = auth.user, !submitLoading else { return }

		submitLoading = true
		submitError = nil

		Task {
			defer { submitLoading = false }

			do {
				let customer = try await RegisterService().customer(
					CustomerCreatePayload(
						user: .init(
							id: user.id,
							name: model.name
						),
						customer: .init(
							height: model.height,
							weight: model.weight,
							bmi: model.bmi,
							birthdate: ISO8601DateFormatter().string(from: model.birthdate),
							gender: model.gender,
							activityLevel: model.activityLevel,
							latitude: model.latitude,
							longitude: model.longitude,

						),
						physique: .init(
							kind: model.goal,
							targetWeight: 75
						)
					)
				)

				var updated = user
				updated.customer = customer

				auth.setUser(updated)
			} catch {
				submitError = error.localizedDescription
			}
		}
	}
}
