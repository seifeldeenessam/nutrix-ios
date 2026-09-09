//
//  NutritionDiaryService.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

struct NutritionDiaryService {
	func diary(date: String) async throws -> NutritionDiary {
		try await api.get("/nutrition/diary?date=\(date)")
	}

	func summary(range: String) async throws -> [NutritionDaySummary] {
		try await api.get("/nutrition/diary/summary?range=\(range)")
	}

	func addMeal(diaryId: String, name: String) async throws -> NutritionDiaryMeal {
		try await api.post("/nutrition/diary/\(diaryId)/meals", ["name": name])
	}

	func removeMeal(mealId: String) async throws -> NutritionDiaryMeal {
		try await api.delete("/nutrition/diary/meals/\(mealId)")
	}

	func addDish(mealId: String, name: String) async throws -> NutritionDiaryMealDish {
		try await api.post("/nutrition/diary/meals/\(mealId)/dishes", ["name": name])
	}

	func removeDish(dishId: String) async throws -> NutritionDiaryMealDish {
		try await api.delete("/nutrition/diary/dishes/\(dishId)")
	}

	func addIngredient(dishId: String, ingredient: IngredientLogPayload) async throws -> NutritionDiaryMealDishIngredient {
		try await api.post("/nutrition/diary/dishes/\(dishId)/ingredients", ingredient)
	}

	func logDish(diaryId: String, _ payload: LogDishPayload) async throws -> NutritionDiaryMealDish {
		try await api.post("/nutrition/diary/\(diaryId)/log-dish", payload)
	}

	func removeIngredient(ingredientId: String) async throws -> NutritionDiaryMealDishIngredient {
		try await api.delete("/nutrition/diary/ingredients/\(ingredientId)")
	}

	func addSupplement(diaryId: String, name: String, quantity: Double, unit: SupplementUnit) async throws -> NutritionDiarySupplement {
		try await api.post("/nutrition/diary/\(diaryId)/supplements", SupplementLogPayload(name: name, quantity: quantity, unit: unit))
	}

	func removeSupplement(supplementId: String) async throws -> NutritionDiarySupplement {
		try await api.delete("/nutrition/diary/supplements/\(supplementId)")
	}

	func addWater(diaryId: String, amount: Double, unit: WaterUnit) async throws -> NutritionDiaryWater {
		try await api.post("/nutrition/diary/\(diaryId)/water", WaterLogPayload(amount: amount, unit: unit))
	}

	func removeWater(waterId: String) async throws -> NutritionDiaryWater {
		try await api.delete("/nutrition/diary/water/\(waterId)")
	}
}
