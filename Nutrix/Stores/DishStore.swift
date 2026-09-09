//
//  DishStore.swift
//  Nutrix
//

import Foundation
import Observation

@Observable
final class DishStore {
	static let shared = DishStore()

	private(set) var templates: [DishTemplate] = []
	private(set) var isLoading = false
	private(set) var errorMessage: String?

	private let service = DishService()

	func load() async {
		isLoading = true
		errorMessage = nil
		do {
			templates = try await service.list()
		} catch {
			errorMessage = error.localizedDescription
		}
		isLoading = false
	}

	@discardableResult
	func save(name: String, ingredients: [IngredientLogPayload]) async -> DishTemplate? {
		errorMessage = nil
		do {
			let created = try await service.create(DishTemplatePayload(name: name, ingredients: ingredients))
			await load()
			return created
		} catch {
			errorMessage = error.localizedDescription
			return nil
		}
	}

	@discardableResult
	func update(id: String, name: String, ingredients: [IngredientLogPayload]) async -> DishTemplate? {
		errorMessage = nil
		do {
			let updated = try await service.update(id: id, DishTemplatePayload(name: name, ingredients: ingredients))
			await load()
			return updated
		} catch {
			errorMessage = error.localizedDescription
			return nil
		}
	}

	func remove(_ template: DishTemplate) async {
		errorMessage = nil
		do {
			try await service.delete(id: template.id)
			templates.removeAll { $0.id == template.id }
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func resync(_ template: DishTemplate) async {
		errorMessage = nil
		do {
			let fresh = try await service.resync(id: template.id)
			if let idx = templates.firstIndex(where: { $0.id == fresh.id }) {
				templates[idx] = fresh
			}
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func logToToday(template: DishTemplate, mealName: String, multiplier: Double) async -> Bool {
		errorMessage = nil
		guard let diaryId = NutritionStore.shared.todayDiary?.id else {
			errorMessage = "No diary loaded yet."
			return false
		}
		do {
			_ = try await service.logDish(
				diaryId: diaryId,
				LogDishPayload(mealName: mealName, templateId: template.id, dishName: nil, ingredients: nil, multiplier: multiplier)
			)
			await NutritionStore.shared.refreshAfterDiaryChange()
			return true
		} catch {
			errorMessage = error.localizedDescription
			return false
		}
	}
}
