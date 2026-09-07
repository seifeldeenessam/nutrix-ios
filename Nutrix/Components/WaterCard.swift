//
//  WaterCard.swift
//  Nutrix
//
//  Water intake against the day's target: a running total, a quick-add pill,
//  and a segmented bar that fills one glass at a time.
//

import SwiftUI

struct WaterCard: View {
	var current: Double
	var target: Double
	var unitLabel: String
	var quickAdd: Double
	var glassSize: Double
	var onAdd: () -> Void

	private var glasses: Int { glassSize > 0 ? Int((target / glassSize).rounded()) : 0 }
	private var filled: Double { glassSize > 0 ? current / glassSize : 0 }

	var body: some View {
		Card {
			VStack(alignment: .leading, spacing: 14) {
				HStack(alignment: .firstTextBaseline) {
					VStack(alignment: .leading, spacing: 6) {
						NxText("Water", variant: .overline, color: .muted)
						HStack(alignment: .firstTextBaseline, spacing: 4) {
							NxText(NutritionFormat.integer(current), variant: .h2)
							NxText("/ \(NutritionFormat.integer(target)) \(unitLabel)", variant: .bodySm, color: .muted)
						}
					}
					Spacer()
					NxButton(
						variant: .filled,
						size: .sm,
						label: "\(Int(quickAdd)) \(unitLabel)",
						startIcon: "plus",
						action: onAdd
					)
				}

				GeometryReader { geo in
					let spacing: CGFloat = 6
					let count = max(glasses, 1)
					let width = (geo.size.width - spacing * CGFloat(count - 1)) / CGFloat(count)
					HStack(spacing: spacing) {
						ForEach(0..<count, id: \.self) { index in
							Capsule()
								.fill(Double(index) < filled ? Colors.accent : Colors.grayLight)
								.frame(width: width, height: 6)
						}
					}
				}
				.frame(height: 6)

				NxText(
					"\(glasses) × \(NutritionFormat.integer(glassSize)) \(unitLabel) to target · all entries shown in \(unitLabel)",
					variant: .caption,
					color: .muted
				)
			}
		}
	}
}

#Preview {
	WaterCard(
		current: 1250,
		target: 2640,
		unitLabel: "ml",
		quickAdd: 250,
		glassSize: 528,
		onAdd: {}
	)
	.padding(24)
}
