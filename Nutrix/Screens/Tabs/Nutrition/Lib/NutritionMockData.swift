//
//  NutritionMockData.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//
//  Placeholder content for nutrition UI that has no backend yet. Every value
//  here is faked so the screens read like the design while the API catches up.
//
//  TODO(api): replace each section with a real endpoint —
//    - burnedCalories   → activity / workout "energy burned" for the day
//    - paceTargetTime   → projected finish time from logging cadence
//    - mealTime         → per-meal logged timestamp
//    - derivedFrom      → onboarding profile snapshot the goal was computed from
//    - recentSearches   → per-customer recent food-search history
//

import Foundation

enum NutritionMock {

	// MARK: Today hero

	static let burnedCalories: Double = 420

	/// "68% of target · on pace for 20:00"
	static func paceLine(eaten: Double, target: Double) -> String {
		let pct = NutritionFormat.percent(eaten, of: target)
		return "\(pct)% of target · on pace for 20:00"
	}

	static let emptyStateTitle = "Nothing logged yet"
	static let emptyStateBody = "Your full day is still ahead. Log breakfast and the rings start filling."

	// MARK: Diary

	private static let mealTimes: [String: String] = [
		"Breakfast": "07:20",
		"Lunch": "12:45",
		"Dinner": "19:10",
		"Snack": "16:05",
	]

	static func mealTime(for mealName: String) -> String {
		mealTimes[mealName] ?? "—"
	}

	// MARK: Add food

	static let recentSearches = ["Whey shake", "Greek yogurt", "Oats 60 g", "Egg, whole"]

	// MARK: Daily targets

	static let derivedFrom = "Male · 28 y · 182 cm · 84 kg · moderately active · lose weight"
	static let targetsSetNote = "set 12 May — edit anytime"
	static let recalculateNote = "Never runs on its own — your edits stay."

	static let calorieFormula = "Mifflin–St Jeor · TDEE 2,800 − 15%"
	static let proteinBasis = "1.8 g per kg bodyweight"
	static let carbBasis = "44% of remaining calories"
	static let fatBasis = "27% of remaining calories"
	static let waterBasis = "35 ml per kg bodyweight"

	// MARK: Trend

	/// Tolerance band for classifying a day as "on target" against its goal.
	static let onTargetTolerance = 0.05
}
