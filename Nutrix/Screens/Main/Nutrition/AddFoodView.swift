//
//  AddFoodView.swift
//  Nutrix
//

import SwiftUI

struct AddFoodView: View {
	var diaryId: String?
	@Environment(\.dismiss) private var dismiss

	@State private var query = ""
	@State private var result: FoodSearchResult?
	@State private var isSearching = false
	@State private var isSaving = false
	@State private var errorMessage: String?

	private let nutritionService = NutritionService()
	private let diaryService = NutritionDiaryService()

	var body: some View {
		NavigationStack {
			VStack(alignment: .leading, spacing: 16) {
				NxTextField(text: $query, placeholder: "e.g. 100g grilled chicken breast")

				NxButton(variant: .filled, label: "Search", loading: isSearching, fullWidth: true, action: search)

				if let result {
					Card {
						VStack(alignment: .leading, spacing: 8) {
							NxText(result.name, variant: .h3)
							NxText(
								"\(result.calories) kcal · P\(result.protein) C\(result.carbohydrates) F\(result.fats)",
								variant: .bodySm,
								color: .muted
							)
						}
					}
					NxButton(variant: .filled, label: "Add to diary", loading: isSaving, fullWidth: true, action: { Task { await addToDiary(result) } })
				}

				if let errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}

				Spacer()
			}
			.padding(24)
			.navigationTitle("Add Food")
		}
	}

	private func search() {
		guard !query.isEmpty else { return }
		isSearching = true
		errorMessage = nil
		Task {
			do {
				result = try await nutritionService.searchFood(query)
			} catch {
				errorMessage = error.localizedDescription
			}
			isSearching = false
		}
	}

	private func addToDiary(_ result: FoodSearchResult) async {
		guard let diaryId else { return }
		isSaving = true
		errorMessage = nil
		do {
			let meal = try await diaryService.addMeal(diaryId: diaryId, name: "Snack")
			let dish = try await diaryService.addDish(mealId: meal.id, name: result.name)
			_ = try await diaryService.addIngredient(dishId: dish.id, ingredient: result)
			await NutritionStore.shared.refreshAfterDiaryChange()
			dismiss()
		} catch {
			errorMessage = error.localizedDescription
		}
		isSaving = false
	}
}
