//
//  NutritionStore.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation
import Observation

@Observable
final class NutritionStore {
	static let shared = NutritionStore()

	private(set) var goal: NutritionGoal?
	private(set) var todayDiary: NutritionDiary?
	private(set) var summary: [NutritionDaySummary] = []
	private(set) var isLoading = false
	private(set) var errorMessage: String?

	private let nutritionService = NutritionService()
	private let diaryService = NutritionDiaryService()

	private var todayKey: String {
		let formatter = DateFormatter()
		formatter.dateFormat = "yyyy-MM-dd"
		return formatter.string(from: Date())
	}

	func loadToday() async {
		isLoading = true
		errorMessage = nil
		do {
			async let goalResult = nutritionService.goal()
			async let diaryResult = diaryService.diary(date: todayKey)
			goal = try await goalResult
			todayDiary = try await diaryResult
		} catch {
			errorMessage = error.localizedDescription
		}
		isLoading = false
	}

	func loadSummary(range: String) async {
		do {
			summary = try await diaryService.summary(range: range)
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func refreshAfterDiaryChange() async {
		await loadToday()
	}

	/// Logs a quick water entry against today's diary and refreshes.
	func logWater(amount: Double, unit: WaterUnit = .milliliter) async {
		guard let diaryId = todayDiary?.id else { return }
		errorMessage = nil
		do {
			_ = try await diaryService.addWater(diaryId: diaryId, amount: amount, unit: unit)
			await loadToday()
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func saveGoal(_ payload: NutritionGoalUpdatePayload) async {
		errorMessage = nil
		do {
			goal = try await nutritionService.updateGoal(payload)
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func recalculateGoal() async {
		errorMessage = nil
		do {
			goal = try await nutritionService.recalculateGoal()
		} catch {
			errorMessage = error.localizedDescription
		}
	}
}
