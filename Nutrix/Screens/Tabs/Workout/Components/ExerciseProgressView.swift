//
//  ExerciseProgressView.swift
//  Nutrix
//
//  One exercise over time: best lifts, an estimated 1RM, the volume trend
//  chart, and a session-by-session list.
//

import Charts
import SwiftUI

struct ExerciseProgressView: View {
	var exercise: Exercise

	@State private var store = WorkoutStore.shared
	@State private var range = "30d"

	@AppStorage("workout.weightUnit") private var unitRaw = WeightUnit.kilogram.rawValue
	private var unit: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .kilogram }

	private let rangeOptions = [
		SegmentedOption(label: "30 Days", value: "30d"),
		SegmentedOption(label: "90 Days", value: "90d"),
		SegmentedOption(label: "All Time", value: "all"),
	]

	private var trend: [WorkoutVolumePoint] { store.progress?.volumeTrend ?? [] }

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				NxText(subtitle, variant: .caption, color: .muted)
				Segmented(options: rangeOptions, value: $range)
				bestRow
				oneRepMaxTile
				trendCard
				sessionList
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.navigationTitle(exercise.name)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .topBarTrailing) {
				Segmented(
					options: [
						SegmentedOption(label: "KG", value: WeightUnit.kilogram.rawValue),
						SegmentedOption(label: "LB", value: WeightUnit.pound.rawValue),
					],
					value: $unitRaw
				)
				.frame(width: 96)
			}
		}
		.task { await store.loadProgress(exerciseId: exercise.id, range: range) }
		.onChange(of: range) { _, newValue in
			Task { await store.loadProgress(exerciseId: exercise.id, range: newValue) }
		}
	}

	// MARK: Best lifts

	private var bestRow: some View {
		HStack(spacing: 12) {
			metricTile(
				label: "Best weight",
				value: WorkoutFormat.weight(displayWeight(store.progress?.bestWeight ?? 0), unit: unit),
				caption: WorkoutMock.bestWeightDelta
			)
			metricTile(
				label: "Best reps",
				value: "\(store.progress?.bestReps ?? 0) reps",
				caption: WorkoutMock.bestRepsContext
			)
		}
	}

	private func metricTile(label: String, value: String, caption: String) -> some View {
		VStack(alignment: .leading, spacing: 6) {
			NxText(label, variant: .overline, color: .muted)
			NxText(value, variant: .h2).minimumScaleFactor(0.6).lineLimit(1)
			NxText(caption, variant: .caption, color: .muted)
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.padding(16)
		.background(Colors.backgroundAlt)
		.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
	}

	private var oneRepMaxTile: some View {
		let value = OneRepMax.epley(
			weight: store.progress?.bestWeight ?? 0,
			reps: store.progress?.bestReps ?? 0
		)
		return HStack {
			NxText("Est. 1RM", variant: .overline, color: .muted)
			Spacer()
			NxText(WorkoutFormat.weight(displayWeight(value), unit: unit), variant: .h3)
			NxText("Epley · from top set", variant: .caption, color: .muted)
		}
		.padding(16)
		.background(Colors.surface)
		.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
		.overlay {
			RoundedRectangle(cornerRadius: 14, style: .continuous)
				.stroke(Colors.separator, lineWidth: 1)
		}
	}

	// MARK: Trend

	private var trendCard: some View {
		VStack(alignment: .leading, spacing: 12) {
			HStack {
				NxText("Volume trend", variant: .overline, color: .muted)
				Spacer()
				HStack(spacing: 4) {
					Image(systemName: "arrow.up.right").font(.system(size: 10, weight: .bold))
					Text(WorkoutMock.volumeTrendDelta).font(.manrope(.semibold, size: 12))
				}
				.foregroundStyle(Colors.text)
				.padding(.horizontal, 8)
				.padding(.vertical, 4)
				.background(Colors.backgroundAlt)
				.clipShape(Capsule())
			}

			if let last = trend.last {
				HStack(alignment: .firstTextBaseline, spacing: 6) {
					NxText(WorkoutFormat.integer(last.volume), variant: .h1)
					NxText("kg last session", variant: .bodySm, color: .muted)
				}
			}

			Chart(trend, id: \.date) { point in
				LineMark(x: .value("Date", point.date), y: .value("Volume", point.volume))
					.foregroundStyle(Colors.accent)
					.interpolationMethod(.catmullRom)
				AreaMark(x: .value("Date", point.date), y: .value("Volume", point.volume))
					.foregroundStyle(
						LinearGradient(
							colors: [Colors.accent.opacity(0.12), Colors.accent.opacity(0)],
							startPoint: .top,
							endPoint: .bottom
						)
					)
					.interpolationMethod(.catmullRom)
			}
			.chartYAxis {
				AxisMarks { _ in AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [3, 3])) }
			}
			.chartXAxis {
				AxisMarks(values: .automatic(desiredCount: 3))
			}
			.frame(height: 200)

			NxText("One point per session · reps × weight summed", variant: .caption, color: .subtle)
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.padding(20)
		.background(Colors.surface)
		.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
	}

	// MARK: Session list

	private var sessionList: some View {
		VStack(alignment: .leading, spacing: 0) {
			NxText("Last sessions", variant: .overline, color: .muted)
				.padding(.bottom, 8)

			let peak = trend.map(\.volume).max() ?? 0
			ForEach(Array(trend.reversed().enumerated()), id: \.offset) { _, point in
				HStack {
					NxText(rowDate(point.date), variant: .bodySm)
					if point.volume == peak, peak > 0 { PRBadge() }
					Spacer()
					NxText("\(WorkoutFormat.integer(point.volume)) kg", variant: .bodySm, weight: .semibold)
				}
				.padding(.vertical, 12)
				Divider().overlay(Colors.separator)
			}
		}
	}

	// MARK: Helpers

	private var subtitle: String {
		guard let equipment = exercise.equipment else { return exercise.muscleGroup.label }
		return "\(exercise.muscleGroup.label) · \(equipment.rawValue.capitalized)"
	}

	private func displayWeight(_ kg: Double) -> Double {
		unit == .kilogram ? kg : kg * 2.20462
	}

	private func rowDate(_ raw: String) -> String {
		guard let date = WorkoutDate.parse(raw) else { return raw }
		return WorkoutDate.shortDay(date)
	}
}

#Preview {
	NavigationStack {
		ExerciseProgressView(
			exercise: Exercise(id: "1", name: "Barbell Bench Press", muscleGroup: .chest, equipment: .barbell)
		)
	}
}
