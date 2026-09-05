//
//  NutritionStore.swift
//  Nutrix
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
}
