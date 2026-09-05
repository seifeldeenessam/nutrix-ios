import Charts
import SwiftUI

struct ExerciseProgressView: View {
	var exercise: Exercise

	@State private var store = WorkoutStore.shared
	@State private var range = "30d"

	private let rangeOptions = [
		SegmentedOption(label: "30 Days", value: "30d"),
		SegmentedOption(label: "90 Days", value: "90d"),
		SegmentedOption(label: "All Time", value: "all")
	]

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Segmented(options: rangeOptions, value: $range)

				HStack(spacing: 16) {
					Card {
						VStack(alignment: .leading) {
							NxText("Best Weight", variant: .caption, color: .muted)
							NxText("\(Int(store.progress?.bestWeight ?? 0)) kg", variant: .h3)
						}
					}
					Card {
						VStack(alignment: .leading) {
							NxText("Best Reps", variant: .caption, color: .muted)
							NxText("\(store.progress?.bestReps ?? 0)", variant: .h3)
						}
					}
				}

				Chart(store.progress?.volumeTrend ?? [], id: \.date) { point in
					LineMark(x: .value("Date", point.date), y: .value("Volume", point.volume))
						.foregroundStyle(Colors.accent)
				}
				.frame(height: 220)
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.navigationTitle(exercise.name)
		.task { await store.loadProgress(exerciseId: exercise.id, range: range) }
		.onChange(of: range) { _, newValue in
			Task { await store.loadProgress(exerciseId: exercise.id, range: newValue) }
		}
	}
}
