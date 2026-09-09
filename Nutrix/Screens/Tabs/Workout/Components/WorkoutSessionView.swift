//
//  WorkoutSessionView.swift
//  Nutrix
//
//  The in-progress workout: running timer, per-exercise set logging, a local
//  rest countdown, and the controls to add exercises or finish up.
//

import Combine
import SwiftUI

struct WorkoutSessionView: View {
	var onFinish: (WorkoutSession) -> Void
	var onClose: () -> Void

	@State private var store = WorkoutStore.shared
	@State private var showExercisePicker = false
	@State private var repsInput: [String: String] = [:]
	@State private var weightInput: [String: String] = [:]
	@State private var elapsed = 0
	@State private var restContext: String?
	@State private var isFinishing = false

	@AppStorage("workout.weightUnit") private var unitRaw = WeightUnit.kilogram.rawValue

	private let workoutService = WorkoutService()
	private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
	private let restLength = 90

	private var unit: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .kilogram }
	private var session: WorkoutSession? { store.activeSession }

	var body: some View {
		VStack(spacing: 0) {
			topBar
			statusStrip
			Divider().overlay(Colors.separator)
			content
			bottomBar
		}
		.background(Colors.background.ignoresSafeArea())
		.overlay(alignment: .bottom) { restBar }
		.onReceive(ticker) { _ in
			guard let start = session?.startDate else { return }
			elapsed = max(0, Int(Date().timeIntervalSince(start)))
		}
		.sheet(isPresented: $showExercisePicker) {
			ExercisePickerView(onPick: { exercise in Task { await addExercise(exercise) } })
		}
	}

	// MARK: Top bar

	private var topBar: some View {
		HStack {
			Button(action: onClose) {
				Image(systemName: "chevron.down")
					.font(.system(size: 18, weight: .semibold))
					.foregroundStyle(Colors.text)
			}
			Spacer()
			NxText(session?.muscleFocus ?? "Workout", variant: .body, weight: .bold)
			Spacer()
			Button("Finish") { finish() }
				.font(.manrope(.semibold, size: 15))
				.foregroundStyle(Colors.text)
				.disabled(isFinishing)
		}
		.padding(.horizontal, 20)
		.padding(.vertical, 14)
	}

	// MARK: Status strip

	private var statusStrip: some View {
		HStack(spacing: 12) {
			TimerPill(seconds: elapsed)
			NxText(
				"\(session?.liftCount ?? 0) lifts · \(session?.setCount ?? 0) sets",
				variant: .bodySm,
				color: .muted
			)
			Spacer()
			Segmented(
				options: [
					SegmentedOption(label: "KG", value: WeightUnit.kilogram.rawValue),
					SegmentedOption(label: "LB", value: WeightUnit.pound.rawValue),
				],
				value: $unitRaw
			)
			.frame(width: 108)
		}
		.padding(.horizontal, 20)
		.padding(.vertical, 12)
	}

	// MARK: Content

	private var content: some View {
		ScrollView {
			LazyVStack(spacing: 16) {
				if let session {
					ForEach(session.exercises) { exercise in
						exerciseCard(exercise)
					}
				}
				if session?.exercises.isEmpty ?? true {
					Card {
						NxText(
							"No exercises yet. Add your first lift to start logging sets.",
							variant: .bodySm,
							color: .muted
						)
					}
				}
				if let errorMessage = store.errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}
			}
			.padding(20)
			.padding(.bottom, 120)
		}
	}

	private func exerciseCard(_ exercise: WorkoutSessionExercise) -> some View {
		Card(mode: .elevated) {
			VStack(alignment: .leading, spacing: 4) {
				HStack(alignment: .top) {
					VStack(alignment: .leading, spacing: 2) {
						NxText(exercise.exercise.name, variant: .h3)
						NxText(subtitle(exercise.exercise), variant: .caption, color: .muted)
					}
					Spacer()
					VStack(alignment: .trailing, spacing: 2) {
						NxText("\(exercise.setCount) sets", variant: .caption, color: .muted)
						NxText("\(WorkoutFormat.integer(exercise.volumeKg)) kg", variant: .caption, color: .muted)
					}
				}
				.padding(.bottom, 4)

				ForEach(Array(exercise.sets.enumerated()), id: \.element.id) { index, set in
					SetRow(
						index: index + 1,
						reps: set.reps,
						weightText: WorkoutFormat.weight(set.weight(in: unit), unit: unit),
						volume: Int((Double(set.reps) * set.weight(in: unit)).rounded()),
						isPR: isRecordSet(set, in: exercise)
					)
					if index < exercise.sets.count - 1 {
						Divider().overlay(Colors.separator)
					}
				}

				inputRow(exercise)
					.padding(.top, 12)
			}
		}
	}

	private func inputRow(_ exercise: WorkoutSessionExercise) -> some View {
		HStack(spacing: 10) {
			compactField(placeholder: "Reps", text: repsBinding(exercise.id), keyboard: .numberPad)
			compactField(
				placeholder: unit == .kilogram ? "Weight (kg)" : "Weight (lb)",
				text: weightBinding(exercise.id),
				keyboard: .decimalPad
			)
			NxButton(
				variant: .filled,
				size: .sm,
				label: "Add",
				startIcon: "plus",
				action: { Task { await addSet(exercise) } }
			)
		}
	}

	private func compactField(placeholder: String, text: Binding<String>, keyboard: UIKeyboardType) -> some View {
		TextField(placeholder, text: text)
			.font(.manrope(.medium, size: 15))
			.keyboardType(keyboard)
			.padding(.horizontal, 14)
			.padding(.vertical, 12)
			.background(Colors.surface)
			.clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
			.overlay {
				RoundedRectangle(cornerRadius: 10, style: .continuous)
					.stroke(Colors.grayLight, lineWidth: 1)
			}
	}

	// MARK: Bottom bar

	private var bottomBar: some View {
		HStack(spacing: 12) {
			NxButton(
				variant: .tinted,
				label: "Exercise",
				startIcon: "plus",
				action: { showExercisePicker = true }
			)
			NxButton(
				variant: .filled,
				label: "Finish workout",
				startIcon: "flag",
				loading: isFinishing,
				fullWidth: true,
				action: { finish() }
			)
		}
		.padding(.horizontal, 20)
		.padding(.top, 12)
		.padding(.bottom, 8)
		.background(Colors.background)
	}

	@ViewBuilder
	private var restBar: some View {
		if let restContext {
			RestTimerBar(
				contextLabel: restContext,
				total: restLength,
				onAddTime: {},
				onSkip: { withAnimation { self.restContext = nil } }
			)
			.id(restContext)
			.padding(.horizontal, 16)
			.offset(y: -96)
			.transition(.move(edge: .bottom).combined(with: .opacity))
		}
	}

	// MARK: Bindings

	private func repsBinding(_ id: String) -> Binding<String> {
		Binding(get: { repsInput[id] ?? "" }, set: { repsInput[id] = $0 })
	}

	private func weightBinding(_ id: String) -> Binding<String> {
		Binding(get: { weightInput[id] ?? "" }, set: { weightInput[id] = $0 })
	}

	// MARK: Helpers

	private func subtitle(_ exercise: Exercise) -> String {
		guard let equipment = exercise.equipment else { return exercise.muscleGroup.label }
		return "\(exercise.muscleGroup.label) · \(equipment.rawValue.capitalized)"
	}

	/// Mock record flag: the heaviest set of an exercise we track a PR for.
	/// TODO(api): replace with a real per-set record signal.
	private func isRecordSet(_ set: WorkoutSet, in exercise: WorkoutSessionExercise) -> Bool {
		WorkoutMock.prNote(for: exercise.exercise.name) != nil && exercise.topSet?.id == set.id
	}

	// MARK: Actions

	private func addExercise(_ exercise: Exercise) async {
		guard let sessionId = session?.id else { return }
		do {
			_ = try await workoutService.addExercise(sessionId: sessionId, exerciseId: exercise.id)
			await store.refreshActiveSession()
		} catch {
			// surfaced via store.errorMessage on next load
		}
	}

	private func addSet(_ exercise: WorkoutSessionExercise) async {
		guard
			let reps = Int(repsInput[exercise.id] ?? ""),
			let weight = Double((weightInput[exercise.id] ?? "").replacingOccurrences(of: ",", with: "."))
		else { return }
		do {
			_ = try await workoutService.addSet(
				sessionExerciseId: exercise.id,
				reps: reps,
				weight: weight,
				weightUnit: unit
			)
			repsInput[exercise.id] = ""
			weightInput[exercise.id] = ""
			await store.refreshActiveSession()
			let setNumber = (store.activeSession?.exercises.first { $0.id == exercise.id }?.setCount) ?? exercise.setCount + 1
			withAnimation {
				restContext = "\(exercise.exercise.name) · set \(setNumber)"
			}
		} catch {
			// surfaced via store.errorMessage on next load
		}
	}

	private func finish() {
		guard !isFinishing else { return }
		isFinishing = true
		Task {
			if let finished = await store.finishActiveSession() {
				onFinish(finished)
			} else {
				isFinishing = false
			}
		}
	}
}

#Preview {
	WorkoutSessionView(onFinish: { _ in }, onClose: {})
}
