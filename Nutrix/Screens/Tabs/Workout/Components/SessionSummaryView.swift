//
//  SessionSummaryView.swift
//  Nutrix
//
//  Post-workout recap: headline stats, any personal records, session notes,
//  and the way back to the home screen or history.
//

import SwiftUI

struct SessionSummaryView: View {
	var session: WorkoutSession
	var onDone: () -> Void
	var onViewHistory: () -> Void

	@State private var progressExercise: Exercise?

	@AppStorage("workout.weightUnit") private var unitRaw = WeightUnit.kilogram.rawValue
	private var unit: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .kilogram }

	/// Exercises we have a mock PR note for. TODO(api): real record list.
	private var records: [WorkoutSessionExercise] {
		session.exercises.filter { WorkoutMock.prNote(for: $0.exercise.name) != nil }
	}

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 28) {
				headline
				statGrid
				if !records.isEmpty { recordsSection }
				if let notes = session.notes, !notes.isEmpty { notesSection(notes) }
			}
			.padding(24)
			.padding(.bottom, 120)
		}
		.background(Colors.background.ignoresSafeArea())
		.safeAreaInset(edge: .bottom) { footer }
		.navigationDestination(item: $progressExercise) { exercise in
			ExerciseProgressView(exercise: exercise)
		}
	}

	// MARK: Headline

	private var headline: some View {
		VStack(alignment: .leading, spacing: 12) {
			Image(systemName: "checkmark")
				.font(.system(size: 20, weight: .bold))
				.foregroundStyle(Colors.white)
				.frame(width: 48, height: 48)
				.background(Colors.black)
				.clipShape(Circle())

			NxText("Session logged", variant: .display)
			NxText(subtitleLine, variant: .bodySm, color: .muted)
		}
	}

	private var subtitleLine: String {
		guard let date = session.startDate else { return session.muscleFocus }
		return "\(session.muscleFocus) — \(WorkoutDate.longDay(date))"
	}

	// MARK: Stats

	private var statGrid: some View {
		let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
		return LazyVGrid(columns: columns, spacing: 12) {
			StatTile(label: "Duration", value: durationValue, unit: startedLine)
			StatTile(
				label: "Total volume",
				value: WorkoutFormat.integer(session.totalVolumeKg),
				unit: "kg lifted"
			)
			StatTile(
				label: "Sets",
				value: "\(session.setCount)",
				unit: "across \(session.liftCount) lift\(session.liftCount == 1 ? "" : "s")"
			)
			StatTile(
				label: "New PRs",
				value: "\(records.count)",
				unit: records.first?.exercise.name.lowercased() ?? "none"
			)
		}
	}

	private var durationValue: String {
		if let minutes = session.durationMinutes {
			return WorkoutFormat.duration(seconds: minutes * 60)
		}
		return "—"
	}

	private var startedLine: String {
		guard let start = session.startDate else { return "start —" }
		return "start \(WorkoutDate.clock(start))"
	}

	// MARK: Records

	private var recordsSection: some View {
		VStack(alignment: .leading, spacing: 10) {
			NxText("Personal record", variant: .overline, color: .muted)
			ForEach(records) { exercise in
				Button {
					progressExercise = exercise.exercise
				} label: {
					HStack(spacing: 12) {
						Image(systemName: "chart.line.uptrend.xyaxis")
							.font(.system(size: 18, weight: .semibold))
							.foregroundStyle(Colors.text)
						VStack(alignment: .leading, spacing: 2) {
							NxText(exercise.exercise.name, variant: .body, weight: .semibold)
							NxText(
								WorkoutMock.prNote(for: exercise.exercise.name)?.line ?? "",
								variant: .bodySm,
								color: .muted
							)
						}
						Spacer(minLength: 8)
						Image(systemName: "chevron.right")
							.font(.system(size: 14, weight: .semibold))
							.foregroundStyle(Colors.textMuted)
					}
					.padding(16)
					.frame(maxWidth: .infinity, alignment: .leading)
					.overlay {
						RoundedRectangle(cornerRadius: 14, style: .continuous)
							.stroke(Colors.separator, lineWidth: 1)
					}
				}
				.buttonStyle(NxPressStyle())
			}
		}
	}

	// MARK: Notes

	private func notesSection(_ notes: String) -> some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack(spacing: 6) {
				Image(systemName: "bookmark")
					.font(.system(size: 12, weight: .semibold))
					.foregroundStyle(Colors.textMuted)
				NxText("Session notes", variant: .overline, color: .muted)
			}
			NxText(notes, variant: .body)
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.padding(16)
		.background(Colors.surface)
		.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
	}

	// MARK: Footer

	private var footer: some View {
		VStack(spacing: 8) {
			NxButton(variant: .filled, label: "Done", fullWidth: true, action: onDone)
			Button("View in history", action: onViewHistory)
				.font(.manrope(.semibold, size: 14))
				.foregroundStyle(Colors.textSecondary)
				.buttonStyle(NxPressStyle())
		}
		.padding(.horizontal, 24)
		.padding(.top, 12)
		.padding(.bottom, 8)
		.background(Colors.background)
	}
}
