import SwiftUI

struct WorkoutSessionView: View {
	@State private var store = WorkoutStore.shared
	@State private var showExercisePicker = false
	@State private var showHistory = false
	@State private var repsInput: [String: String] = [:]
	@State private var weightInput: [String: String] = [:]

	private let workoutService = WorkoutService()

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 24) {
				if let session = store.activeSession {
					ForEach(session.exercises) { sessionExercise in
						Card {
							VStack(alignment: .leading, spacing: 12) {
								NxText(sessionExercise.exercise.name, variant: .h3)

								ForEach(sessionExercise.sets) { set in
									NxText("\(set.reps) reps × \(Int(set.weight)) \(set.weightUnit == .kilogram ? "kg" : "lb")", variant: .bodySm)
								}

								HStack(spacing: 8) {
									NxTextField(text: repsBinding(sessionExercise.id), placeholder: "Reps")
									NxTextField(text: weightBinding(sessionExercise.id), placeholder: "Weight (kg)")
									NxButton(variant: .filled, label: "Add", action: { Task { await addSet(sessionExercise) } })
								}
							}
						}
					}

					NxButton(variant: .outlined, label: "Add Exercise", fullWidth: true, action: { showExercisePicker = true })
					NxButton(variant: .filled, label: "Finish Workout", fullWidth: true, action: { Task { await store.finishActiveSession() } })
				} else {
					NxButton(variant: .filled, label: "Start Workout", fullWidth: true, action: { Task { await store.startSession() } })
				}

				NxButton(variant: .outlined, label: "History", fullWidth: true, action: { showHistory = true })

				if let errorMessage = store.errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.sheet(isPresented: $showExercisePicker) {
			ExercisePickerView(onPick: { exercise in Task { await addExercise(exercise) } })
		}
		.navigationDestination(isPresented: $showHistory) {
			WorkoutHistoryView()
		}
	}

	private func repsBinding(_ id: String) -> Binding<String> {
		Binding(get: { repsInput[id] ?? "" }, set: { repsInput[id] = $0 })
	}

	private func weightBinding(_ id: String) -> Binding<String> {
		Binding(get: { weightInput[id] ?? "" }, set: { weightInput[id] = $0 })
	}

	private func addExercise(_ exercise: Exercise) async {
		guard let sessionId = store.activeSession?.id else { return }
		do {
			_ = try await workoutService.addExercise(sessionId: sessionId, exerciseId: exercise.id)
			await store.refreshActiveSession()
		} catch {
			// surfaced via store.errorMessage on next load
		}
	}

	private func addSet(_ sessionExercise: WorkoutSessionExercise) async {
		guard
			let reps = Int(repsInput[sessionExercise.id] ?? ""),
			let weight = Double(weightInput[sessionExercise.id] ?? "")
		else { return }
		do {
			_ = try await workoutService.addSet(sessionExerciseId: sessionExercise.id, reps: reps, weight: weight, weightUnit: .kilogram)
			repsInput[sessionExercise.id] = ""
			weightInput[sessionExercise.id] = ""
			await store.refreshActiveSession()
		} catch {
			// surfaced via store.errorMessage on next load
		}
	}
}
