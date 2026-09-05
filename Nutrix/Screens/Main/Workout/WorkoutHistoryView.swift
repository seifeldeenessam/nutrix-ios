import SwiftUI

struct WorkoutHistoryView: View {
	@State private var store = WorkoutStore.shared
	@State private var selectedExercise: Exercise?

	var body: some View {
		List(store.history) { session in
			Section(session.date) {
				if session.exercises.isEmpty {
					NxText("No exercises logged", variant: .bodySm, color: .muted)
				}
				ForEach(session.exercises) { sessionExercise in
					Button { selectedExercise = sessionExercise.exercise } label: {
						VStack(alignment: .leading, spacing: 4) {
							NxText(sessionExercise.exercise.name, variant: .body)
							NxText("\(sessionExercise.sets.count) sets", variant: .caption, color: .muted)
						}
					}
				}
			}
		}
		.navigationTitle("History")
		.task { await store.loadHistory() }
		.navigationDestination(item: $selectedExercise) { exercise in
			ExerciseProgressView(exercise: exercise)
		}
	}
}
