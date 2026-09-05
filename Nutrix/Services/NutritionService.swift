//
//  NutritionService.swift
//  Nutrix
//

import Foundation

struct NutritionService {
	func goal() async throws -> NutritionGoal {
		try await api.get("/nutrition/goal")
	}

	func updateGoal(_ payload: NutritionGoalUpdatePayload) async throws -> NutritionGoal {
		try await api.patch("/nutrition/goal", payload)
	}

	func recalculateGoal() async throws -> NutritionGoal {
		try await api.post("/nutrition/goal/calculate")
	}

	func searchFood(_ query: String) async throws -> FoodSearchResult {
		try await api.post("/nutrition/food-search", ["query": query])
	}
}
