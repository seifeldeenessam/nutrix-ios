import SwiftUI

struct ExercisePickerView: View {
	var onPick: (Exercise) -> Void
	@Environment(\.dismiss) private var dismiss

	@State private var query = ""
	@State private var results: [Exercise] = []
	@State private var errorMessage: String?

	private let exerciseService = ExerciseService()

	var body: some View {
		NavigationStack {
			VStack(spacing: 12) {
				NxTextField(text: $query, placeholder: "Search exercises")
					.onChange(of: query) { _, newValue in
						Task { await search(newValue) }
					}

				List(results) { exercise in
					Button {
						onPick(exercise)
						dismiss()
					} label: {
						VStack(alignment: .leading) {
							NxText(exercise.name, variant: .body)
							NxText(exercise.muscleGroup.label, variant: .caption, color: .muted)
						}
					}
				}
				.listStyle(.plain)

				if let errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}
			}
			.padding(.top, 16)
			.navigationTitle("Add Exercise")
			.task { await search("") }
		}
	}

	private func search(_ query: String) async {
		do {
			results = try await exerciseService.search(query: query)
		} catch {
			errorMessage = error.localizedDescription
		}
	}
}
