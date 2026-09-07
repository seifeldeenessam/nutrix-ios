//
//  NutritionTrendView.swift
//  Nutrix
//
//  Intake vs. target over the last 7 or 30 days: a headline average, a chart,
//  a hit-rate summary, and a per-day list.
//

import Charts
import SwiftUI

struct NutritionTrendView: View {
	@State private var store = NutritionStore.shared
	@State private var range = "7d"
	@State private var metric: TrendMetric = .calories

	private let rangeOptions = [
		SegmentedOption(label: "7 Days", value: "7d"),
		SegmentedOption(label: "30 Days", value: "30d")
	]

	private var days: [NutritionDaySummary] { store.summary }

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 24) {
				header
				Segmented(options: rangeOptions, value: $range)
				metricChips
				averageCard
				summaryTiles
				dayList
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.toolbar(.hidden, for: .navigationBar)
		.task { await store.loadSummary(range: range) }
		.onChange(of: range) { _, newValue in
			Task { await store.loadSummary(range: newValue) }
		}
	}

	// MARK: Header

	private var header: some View {
		VStack(spacing: 2) {
			NxText("Trend", variant: .h3)
			NxText("Intake vs. target", variant: .caption, color: .muted)
		}
		.frame(maxWidth: .infinity)
	}

	private var metricChips: some View {
		ScrollView(.horizontal, showsIndicators: false) {
			HStack(spacing: 8) {
				ForEach(TrendMetric.allCases) { option in
					Chip(label: option.label, selected: metric == option, onSelect: { _ in metric = option })
				}
			}
		}
	}

	// MARK: Average

	private var averageValues: (average: Double, target: Double) {
		guard !days.isEmpty else { return (0, 0) }
		let values = days.map { metric.value(in: $0) }
		let targets = days.map { metric.target(in: $0) }
		return (values.reduce(0, +) / Double(values.count), targets.reduce(0, +) / Double(targets.count))
	}

	private var deltaLabel: String {
		let (avg, target) = averageValues
		guard target > 0 else { return "—" }
		let pct = Int(((avg - target) / target * 100).rounded())
		if pct == 0 { return "on target" }
		return pct > 0 ? "\(pct)% over" : "\(abs(pct))% under"
	}

	private var averageCard: some View {
		let (avg, target) = averageValues
		return Card(mode: .elevated) {
			VStack(alignment: .leading, spacing: 12) {
				HStack(alignment: .top) {
					VStack(alignment: .leading, spacing: 4) {
						NxText("Daily average", variant: .overline, color: .muted)
						HStack(alignment: .firstTextBaseline, spacing: 6) {
							NxText(NutritionFormat.integer(avg), variant: .h1)
							NxText("\(metric.unit) · target \(NutritionFormat.integer(target))", variant: .caption, color: .muted)
						}
					}
					Spacer()
					NxText(deltaLabel, variant: .caption, weight: .semibold)
						.padding(.horizontal, 10)
						.padding(.vertical, 6)
						.background(Colors.backgroundAlt)
						.clipShape(Capsule())
				}

				if days.isEmpty {
					NxText("No logged days in range.", variant: .bodySm, color: .muted)
						.frame(maxWidth: .infinity, minHeight: 160, alignment: .center)
				} else {
					chart
				}

				HStack(spacing: 16) {
					legendSwatch("Actual", dashed: false)
					legendSwatch("Target", dashed: true)
					Spacer()
					NxText("Unlogged days omitted", variant: .caption, color: .subtle)
				}
			}
		}
	}

	private var chart: some View {
		Chart(days, id: \.date) { day in
			AreaMark(
				x: .value("Date", NutritionDate.shortDay(day.date)),
				y: .value(metric.label, metric.value(in: day))
			)
			.foregroundStyle(
				.linearGradient(colors: [Colors.accent.opacity(0.18), Colors.accent.opacity(0.02)],
								startPoint: .top, endPoint: .bottom)
			)

			LineMark(
				x: .value("Date", NutritionDate.shortDay(day.date)),
				y: .value(metric.label, metric.value(in: day))
			)
			.foregroundStyle(Colors.accent)
			.symbol(.circle)

			RuleMark(y: .value("Target", metric.target(in: day)))
				.foregroundStyle(Colors.grayMid)
				.lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
		}
		.chartXAxis {
			AxisMarks(values: .automatic(desiredCount: 3)) {
				AxisValueLabel().font(.manrope(.medium, size: 11))
			}
		}
		.chartYAxis(.hidden)
		.frame(height: 180)
	}

	private func legendSwatch(_ label: String, dashed: Bool) -> some View {
		HStack(spacing: 6) {
			Rectangle()
				.fill(dashed ? Colors.grayMid : Colors.accent)
				.frame(width: 14, height: 2)
			NxText(label, variant: .caption, color: .muted)
		}
	}

	// MARK: Summary tiles

	private var summaryTiles: some View {
		let tolerance = NutritionMock.onTargetTolerance
		var onTarget = 0, under = 0, over = 0
		for day in days {
			let target = metric.target(in: day)
			guard target > 0 else { continue }
			let ratio = metric.value(in: day) / target
			if ratio > 1 + tolerance { over += 1 }
			else if ratio < 1 - tolerance { under += 1 }
			else { onTarget += 1 }
		}
		return HStack(spacing: 12) {
			StatTile(label: "On target", value: "\(onTarget)", unit: "of \(days.count) days")
			StatTile(label: "Under", value: "\(under)", unit: "days")
			StatTile(label: "Over", value: "\(over)", unit: "day\(over == 1 ? "" : "s")")
		}
	}

	// MARK: Day list

	private var dayList: some View {
		VStack(alignment: .leading, spacing: 0) {
			HStack {
				NxText("Day", variant: .overline, color: .muted)
				Spacer()
				NxText("Intake / target", variant: .overline, color: .muted)
			}
			.padding(.bottom, 8)

			ForEach(Array(days.enumerated()), id: \.element.date) { index, day in
				if index > 0 { Rectangle().fill(Colors.separator).frame(height: 1) }
				dayRow(day)
			}
		}
	}

	private func dayRow(_ day: NutritionDaySummary) -> some View {
		let value = metric.value(in: day)
		let target = metric.target(in: day)
		let isToday = NutritionDate.isToday(day.date)
		let over = target > 0 && value > target * (1 + NutritionMock.onTargetTolerance)
		let under = target > 0 && value < target * (1 - NutritionMock.onTargetTolerance)

		return HStack(spacing: 8) {
			NxText(NutritionDate.shortDay(day.date), variant: .body, weight: .semibold)
			if isToday { tag("TODAY", filled: true) }
			else if over { tag("OVER", filled: false) }
			else if under { tag("UNDER", filled: false) }
			Spacer()
			HStack(spacing: 4) {
				NxText(NutritionFormat.integer(value), variant: .body, weight: .bold)
				NxText("/ \(NutritionFormat.integer(target))", variant: .bodySm, color: .muted)
			}
		}
		.padding(.vertical, 14)
	}

	private func tag(_ text: String, filled: Bool) -> some View {
		NxText(text, variant: .overline, color: filled ? .inverse : .muted)
			.padding(.horizontal, 8)
			.padding(.vertical, 4)
			.background(filled ? Colors.accent : Color.clear)
			.overlay(Capsule().stroke(filled ? Color.clear : Colors.grayLight, lineWidth: 1))
			.clipShape(Capsule())
	}
}

// MARK: - Metric

enum TrendMetric: String, CaseIterable, Identifiable {
	case calories, protein, carbs, fats, water
	var id: String { rawValue }

	var label: String {
		switch self {
			case .calories: return "Calories"
			case .protein: return "Protein"
			case .carbs: return "Carbs"
			case .fats: return "Fats"
			case .water: return "Water"
		}
	}

	var unit: String { self == .calories ? "kcal" : (self == .water ? "ml" : "g") }

	func value(in day: NutritionDaySummary) -> Double {
		switch self {
			case .calories: return Double(day.calories)
			case .protein: return Double(day.protein)
			case .carbs: return Double(day.carbohydrates)
			case .fats: return Double(day.fats)
			case .water: return day.water
		}
	}

	func target(in day: NutritionDaySummary) -> Double {
		switch self {
			case .calories: return Double(day.goal.targetCalories)
			case .protein: return Double(day.goal.targetProtein)
			case .carbs: return Double(day.goal.targetCarbohydrates)
			case .fats: return Double(day.goal.targetFats)
			case .water: return Double(day.goal.targetWaterIntake ?? 0)
		}
	}
}

#Preview {
	NavigationStack { NutritionTrendView() }
}
