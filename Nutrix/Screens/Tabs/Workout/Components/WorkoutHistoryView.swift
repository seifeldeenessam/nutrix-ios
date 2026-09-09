//
//  WorkoutHistoryView.swift
//  Nutrix
//
//  Completed sessions over time: a totals strip, then each session as a dated
//  card of exercises that drill into per-exercise progress.
//

import SwiftUI

struct WorkoutHistoryView: View {
	@State private var store = WorkoutStore.shared
	@State private var selectedExercise: Exercise?

	@AppStorage("workout.weightUnit") private var unitRaw = WeightUnit.kilogram.rawValue
	private var unit: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .kilogram }

	private var sessions: [WorkoutSession] { store.completedSessions }

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 24) {
				summaryRow
				ForEach(sessions) { session in
					sessionBlock(session)
				}
				if sessions.isEmpty {
					Card {
						NxText("No completed sessions yet.", variant: .bodySm, color: .muted)
					}
				}
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.navigationTitle("History")
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .topBarTrailing) {
				// TODO(filter): open a muscle-group / date-range filter sheet.
				Button {
				} label: {
					Image(systemName: "slider.horizontal.3")
						.foregroundStyle(Colors.text)
				}
			}
		}
		.task { await store.loadHistory() }
		.navigationDestination(item: $selectedExercise) { exercise in
			ExerciseProgressView(exercise: exercise)
		}
	}

	// MARK: Summary

	private var summaryRow: some View {
		let totalVolume = sessions.reduce(0.0) { $0 + $1.totalVolumeKg }
		let durations = sessions.compactMap(\.durationMinutes)
		let avg = durations.isEmpty ? 0 : durations.reduce(0, +) / durations.count

		return HStack(spacing: 12) {
			StatTile(label: "Sessions", value: "\(sessions.count)", unit: "logged")
			StatTile(label: "Volume", value: WorkoutFormat.compact(totalVolume), unit: "kg total")
			StatTile(label: "Avg time", value: WorkoutFormat.minutes(avg), unit: "per session")
		}
	}

	// MARK: Session block

	private func sessionBlock(_ session: WorkoutSession) -> some View {
		VStack(alignment: .leading, spacing: 10) {
			HStack {
				NxText(headerDate(session), variant: .overline, color: .muted)
				Spacer()
				NxText(headerMeta(session), variant: .caption, color: .muted)
			}

			Card(mode: .elevated) {
				VStack(spacing: 0) {
					ForEach(Array(session.exercises.enumerated()), id: \.element.id) { index, exercise in
						Button {
							selectedExercise = exercise.exercise
						} label: {
							exerciseRow(exercise)
						}
						.buttonStyle(NxPressStyle())
						if index < session.exercises.count - 1 {
							Divider().overlay(Colors.separator)
						}
					}
				}
			}
		}
	}

	private func exerciseRow(_ exercise: WorkoutSessionExercise) -> some View {
		HStack(spacing: 10) {
			VStack(alignment: .leading, spacing: 3) {
				HStack(spacing: 6) {
					NxText(exercise.exercise.name, variant: .body, weight: .semibold)
					if WorkoutMock.prNote(for: exercise.exercise.name) != nil {
						PRBadge()
					}
				}
				NxText(topSetLine(exercise), variant: .caption, color: .muted)
			}
			Spacer(minLength: 8)
			Image(systemName: "chevron.right")
				.font(.system(size: 14, weight: .semibold))
				.foregroundStyle(Colors.textMuted)
		}
		.padding(.vertical, 12)
		.contentShape(Rectangle())
	}

	// MARK: Helpers

	private func headerDate(_ session: WorkoutSession) -> String {
		guard let date = session.startDate else { return "—" }
		return WorkoutDate.sectionDay(date)
	}

	private func headerMeta(_ session: WorkoutSession) -> String {
		var parts: [String] = []
		if let minutes = session.durationMinutes { parts.append("\(minutes) min") }
		parts.append("\(WorkoutFormat.integer(session.totalVolumeKg)) kg")
		return parts.joined(separator: " · ")
	}

	private func topSetLine(_ exercise: WorkoutSessionExercise) -> String {
		guard let top = exercise.topSet else { return "\(exercise.setCount) sets" }
		let summary = WorkoutFormat.setSummary(
			reps: top.reps,
			weight: top.weight(in: unit),
			unit: unit
		)
		return "\(exercise.setCount) set\(exercise.setCount == 1 ? "" : "s") · top \(summary)"
	}
}

#Preview {
	NavigationStack { WorkoutHistoryView() }
}
