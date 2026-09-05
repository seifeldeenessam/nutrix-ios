//
//  NutritionTrendView.swift
//  Nutrix
//

import Charts
import SwiftUI

struct NutritionTrendView: View {
	@State private var store = NutritionStore.shared
	@State private var range = "7d"

	private let rangeOptions = [
		SegmentedOption(label: "7 Days", value: "7d"),
		SegmentedOption(label: "30 Days", value: "30d")
	]

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Segmented(options: rangeOptions, value: $range)

				Chart(store.summary, id: \.date) { day in
					LineMark(x: .value("Date", day.date), y: .value("Calories", day.calories))
						.foregroundStyle(Colors.accent)
					LineMark(x: .value("Date", day.date), y: .value("Goal", day.goal.targetCalories))
						.foregroundStyle(Colors.grayMid)
						.lineStyle(StrokeStyle(dash: [4, 4]))
				}
				.frame(height: 220)
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.navigationTitle("Trend")
		.task { await store.loadSummary(range: range) }
		.onChange(of: range) { _, newValue in
			Task { await store.loadSummary(range: newValue) }
		}
	}
}
