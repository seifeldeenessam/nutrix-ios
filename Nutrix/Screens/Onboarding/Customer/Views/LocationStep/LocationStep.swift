//
//  LocationStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct LocationStep: View {
	var model: OnboardingCustomerStore
	@State private var status: LocationStatus = .idle

	enum LocationStatus { case idle, fetching, fetched }

	var body: some View {
		Group {
			if status == .fetched {
				VStack(spacing: 12) {
					Image(systemName: "checkmark.circle")
						.font(.system(size: 36, weight: .light))
						.foregroundStyle(Colors.success)
					Text("Location found")
						.font(.manrope(.semibold, size: 16))
						.foregroundStyle(Colors.success)
					NxText("Cairo, CA", variant: .bodySm, color: .muted)
				}
				.padding(24)
				.frame(maxWidth: .infinity)
				.background(Colors.surface)
				.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
			} else {
				VStack(spacing: 16) {
					Image(systemName: "mappin")
						.font(.system(size: 40, weight: .light))
						.foregroundStyle(Colors.textTertiary)
					Text("Allow location access")
						.font(.manrope(.semibold, size: 16))
						.foregroundStyle(Colors.text)
					NxText("We use your location to suggest nearby coaches.", variant: .bodySm, color: .muted, alignment: .center)
					NxButton(
						variant: .outlined,
						label: "Find my location",
						disabled: status == .fetching,
						fullWidth: true
					) { findLocation() }
				}
				.padding(24)
				.frame(maxWidth: .infinity)
				.background(Colors.surface)
				.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
			}
		}
		.onAppear { if model.latitude != nil { status = .fetched } }
	}

	private func findLocation() {
		status = .fetching

		Task {
			try? await Task.sleep(nanoseconds: 1_200_000_000)

			model.latitude = 40.7484
			model.longitude = -73.9857
			status = .fetched
		}
	}
}
