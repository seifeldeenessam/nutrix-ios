//
//  DishService.swift
//  Nutrix
//
//  Saved dish templates: CRUD plus logging one into today's diary.
//

import Foundation

struct DeletedId: Decodable { let id: String }

struct DishService {
	func list() async throws -> [DishTemplate] {
		try await api.get("/nutrition/dishes")
	}

	func create(_ payload: DishTemplatePayload) async throws -> DishTemplate {
		try await api.post("/nutrition/dishes", payload)
	}

	func update(id: String, _ payload: DishTemplatePayload) async throws -> DishTemplate {
		try await api.patch("/nutrition/dishes/\(id)", payload)
	}

	@discardableResult
	func delete(id: String) async throws -> DeletedId {
		try await api.delete("/nutrition/dishes/\(id)")
	}

	func resync(id: String) async throws -> DishTemplate {
		try await api.post("/nutrition/dishes/\(id)/resync")
	}

	func logDish(diaryId: String, _ payload: LogDishPayload) async throws -> NutritionDiaryMealDish {
		try await api.post("/nutrition/diary/\(diaryId)/log-dish", payload)
	}
}
