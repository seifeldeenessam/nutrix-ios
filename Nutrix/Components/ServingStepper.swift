//
//  ServingStepper.swift
//  Nutrix
//
//  Serving-size control for the add-food sheet: a minus/plus stepper around a
//  large gram value, plus quick-select preset chips.
//

import SwiftUI

struct ServingPreset: Identifiable {
	var label: String
	var grams: Double
	var id: String { label }
}

struct ServingStepper: View {
	@Binding var grams: Double
	var step: Double = 1
	var presets: [ServingPreset] = []

	var body: some View {
		VStack(spacing: 16) {
			HStack(spacing: 16) {
				stepButton("minus") { grams = max(step, grams - step) }

				HStack(alignment: .firstTextBaseline, spacing: 4) {
					NxText("\(Int(grams.rounded()))", variant: .h1)
					NxText("g", variant: .body, color: .muted)
				}
				.frame(maxWidth: .infinity)
				.padding(.vertical, 18)
				.background(Colors.backgroundAlt)
				.clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

				stepButton("plus") { grams += step }
			}

			if !presets.isEmpty {
				ScrollView(.horizontal, showsIndicators: false) {
					HStack(spacing: 8) {
						ForEach(presets) { preset in
							Chip(
								label: preset.label,
								selected: Int(grams.rounded()) == Int(preset.grams.rounded()),
								onSelect: { _ in grams = preset.grams }
							)
						}
					}
				}
			}
		}
	}

	private func stepButton(_ icon: String, action: @escaping () -> Void) -> some View {
		Button(action: action) {
			Image(systemName: icon)
				.font(.system(size: 18, weight: .bold))
				.foregroundStyle(Colors.text)
				.frame(width: 48, height: 48)
				.overlay(Circle().stroke(Colors.grayLight, lineWidth: 1))
		}
		.buttonStyle(NxPressStyle())
	}
}

#Preview {
	ServingStepper(
		grams: .constant(172),
		presets: [
			ServingPreset(label: "100 g", grams: 100),
			ServingPreset(label: "1 breast (172 g)", grams: 172),
			ServingPreset(label: "1 oz", grams: 28),
			ServingPreset(label: "1 cup diced", grams: 140)
		]
	)
	.padding(24)
}
