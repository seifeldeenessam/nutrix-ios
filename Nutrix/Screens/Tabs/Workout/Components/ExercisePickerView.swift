//
//  ExercisePickerView.swift
//  Nutrix
//
//  Bottom sheet for adding exercises to the active session: search, filter by
//  muscle group, and add several without leaving the sheet.
//

import SwiftUI

struct ExercisePickerView: View {
	var onPick: (Exercise) -> Void

	@Environment(\.dismiss) private var dismiss

	@State private var query = ""
	@State private var muscleGroup: MuscleGroup?
	@State private var results: [Exercise] = []
	@State private var added: Set<String> = []
	@State private var errorMessage: String?

	private let exerciseService = ExerciseService()

	var body: some View {
		VStack(alignment: .leading, spacing: 16) {
			header
			searchField
			filterRow
			resultsHeader
			resultsList
		}
		.padding(.top, 20)
		.background(Colors.background.ignoresSafeArea())
		.task { await search() }
		.onChange(of: query) { _, _ in Task { await search() } }
		.onChange(of: muscleGroup) { _, _ in Task { await search() } }
	}

	// MARK: Header

	private var header: some View {
		HStack {
			NxText("Add exercise", variant: .h1)
			Spacer()
			Button {
				dismiss()
			} label: {
				Image(systemName: "xmark")
					.font(.system(size: 14, weight: .bold))
					.foregroundStyle(Colors.text)
					.frame(width: 32, height: 32)
					.background(Colors.backgroundAlt)
					.clipShape(Circle())
			}
		}
		.padding(.horizontal, 24)
	}

	private var searchField: some View {
		HStack(spacing: 10) {
			Image(systemName: "magnifyingglass")
				.font(.system(size: 16, weight: .medium))
				.foregroundStyle(Colors.textMuted)
			TextField("Search exercises", text: $query)
				.font(.manrope(.medium, size: 16))
				.autocorrectionDisabled()
				.textInputAutocapitalization(.never)
			if !query.isEmpty {
				Button {
					query = ""
				} label: {
					Image(systemName: "xmark.circle.fill")
						.font(.system(size: 16))
						.foregroundStyle(Colors.textMuted)
				}
			}
		}
		.padding(.horizontal, 16)
		.padding(.vertical, 14)
		.background(Colors.surface)
		.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
		.overlay {
			RoundedRectangle(cornerRadius: 14, style: .continuous)
				.stroke(Colors.grayLight, lineWidth: 1)
		}
		.padding(.horizontal, 24)
	}

	private var filterRow: some View {
		ScrollView(.horizontal, showsIndicators: false) {
			HStack(spacing: 8) {
				Chip(label: "All", selected: muscleGroup == nil) { _ in muscleGroup = nil }
				ForEach(MuscleGroup.allCases, id: \.self) { group in
					Chip(label: group.label, selected: muscleGroup == group) { _ in
						muscleGroup = group
					}
				}
			}
			.padding(.horizontal, 24)
		}
	}

	private var resultsHeader: some View {
		HStack {
			NxText("\(results.count) result\(results.count == 1 ? "" : "s")", variant: .overline, color: .muted)
			Spacer()
			NxText("Last logged", variant: .overline, color: .muted)
		}
		.padding(.horizontal, 24)
	}

	private var resultsList: some View {
		ScrollView {
			LazyVStack(spacing: 0) {
				ForEach(results) { exercise in
					row(exercise)
					Divider().overlay(Colors.separator)
				}
				if let errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
						.padding(24)
				}
			}
		}
	}

	private func row(_ exercise: Exercise) -> some View {
		HStack(spacing: 12) {
			VStack(alignment: .leading, spacing: 3) {
				NxText(exercise.name, variant: .body, weight: .semibold)
				NxText(subtitle(exercise), variant: .caption, color: .muted)
			}
			Spacer(minLength: 8)
			NxText(
				WorkoutMock.lastLogged(for: exercise.name) ?? "never",
				variant: .bodySm,
				color: .subtle
			)
			Button {
				add(exercise)
			} label: {
				Image(systemName: added.contains(exercise.id) ? "checkmark" : "plus")
					.font(.system(size: 15, weight: .bold))
					.foregroundStyle(added.contains(exercise.id) ? Colors.white : Colors.text)
					.frame(width: 32, height: 32)
					.background(added.contains(exercise.id) ? Colors.black : Colors.backgroundAlt)
					.clipShape(Circle())
			}
			.buttonStyle(NxPressStyle())
		}
		.padding(.horizontal, 24)
		.padding(.vertical, 14)
	}

	// MARK: Helpers

	private func subtitle(_ exercise: Exercise) -> String {
		guard let equipment = exercise.equipment else { return exercise.muscleGroup.label }
		return "\(exercise.muscleGroup.label) · \(equipment.rawValue.capitalized)"
	}

	private func add(_ exercise: Exercise) {
		onPick(exercise)
		added.insert(exercise.id)
	}

	private func search() async {
		do {
			results = try await exerciseService.search(query: query, muscleGroup: muscleGroup)
		} catch {
			errorMessage = error.localizedDescription
		}
	}
}

#Preview {
	ExercisePickerView(onPick: { _ in })
}
