//
//  CalorieRing.swift
//  Nutrix
//
//  The nutrition hero: one large ring showing calories left against the day's
//  budget (target + calories burned). Empty track when nothing is logged.
//

import SwiftUI

struct CalorieRing: View {
	var eaten: Double
	var target: Double
	var burned: Double
	var diameter: CGFloat = 176

	private var budget: Double { target + burned }
	private var remaining: Double { budget - eaten }

	private var progress: Double {
		guard budget > 0 else { return 0 }
		return min(max(eaten / budget, 0), 1)
	}

	var body: some View {
		ZStack {
			Circle().stroke(Colors.grayLight, lineWidth: 12)
			Circle()
				.trim(from: 0, to: progress)
				.stroke(Colors.accent, style: StrokeStyle(lineWidth: 12, lineCap: .round))
				.rotationEffect(.degrees(-90))

			VStack(spacing: 2) {
				NxText(NutritionFormat.integer(max(remaining, 0)), variant: .h1)
					.minimumScaleFactor(0.5)
					.lineLimit(1)
				NxText("KCAL LEFT", variant: .overline, color: .subtle)
			}
			.padding(.horizontal, 24)
		}
		.frame(width: diameter, height: diameter)
		.animation(.easeOut(duration: 0.4), value: progress)
	}
}

#Preview {
	VStack(spacing: 32) {
		CalorieRing(eaten: 1614, target: 2380, burned: 420)
		CalorieRing(eaten: 0, target: 2380, burned: 0)
	}
	.padding(24)
}
