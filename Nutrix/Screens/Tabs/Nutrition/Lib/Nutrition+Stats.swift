//
//  Nutrition+Stats.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//
//  Client-side derivations over the nutrition models: per-meal and per-day
//  macro rollups, plus the number/date formatting the nutrition screens share.
//  Mirrors Workout+Stats.swift.
//

import Foundation

// MARK: - Macro rollups

struct MacroTotals: Equatable {
	var calories: Double = 0
	var protein: Double = 0
	var carbs: Double = 0
	var fats: Double = 0

	static func + (lhs: MacroTotals, rhs: MacroTotals) -> MacroTotals {
		MacroTotals(
			calories: lhs.calories + rhs.calories,
			protein: lhs.protein + rhs.protein,
			carbs: lhs.carbs + rhs.carbs,
			fats: lhs.fats + rhs.fats
		)
	}

	/// protein·4 + carbs·4 + fats·9 — the calories implied by the macro split.
	var impliedCalories: Double { protein * 4 + carbs * 4 + fats * 9 }
}

extension NutritionDiaryMealDishIngredient {
	var macros: MacroTotals {
		MacroTotals(
			calories: Double(calories),
			protein: Double(protein),
			carbs: Double(carbohydrates),
			fats: Double(fats)
		)
	}
}

extension NutritionDiaryMealDish {
	var macros: MacroTotals { ingredients.reduce(MacroTotals()) { $0 + $1.macros } }
	var itemCount: Int { ingredients.count }
}

extension DishTemplate {
	var macros: MacroTotals { ingredients.reduce(MacroTotals()) { $0 + $1.macros } }
	var itemCount: Int { ingredients.count }
}

extension NutritionDiaryMeal {
	var macros: MacroTotals { dishes.reduce(MacroTotals()) { $0 + $1.macros } }
	var itemCount: Int { dishes.reduce(0) { $0 + $1.itemCount } }

	/// Every ingredient in the meal, flattened — used to render item rows.
	var ingredients: [NutritionDiaryMealDishIngredient] {
		dishes.flatMap(\.ingredients)
	}
}

extension NutritionDiary {
	var dayTotals: MacroTotals { meals.reduce(MacroTotals()) { $0 + $1.macros } }
	var waterTotal: Double { waters.reduce(0) { $0 + $1.amount } }
	var itemCount: Int { meals.reduce(0) { $0 + $1.itemCount } }
	var loggedMeals: [NutritionDiaryMeal] { meals.filter { !$0.ingredients.isEmpty } }
	var hasAnythingLogged: Bool { itemCount > 0 || !waters.isEmpty }

	/// `loggedMeals` collapsed so every entry sharing a name renders as one card.
	/// The API stores each logging action as its own `NutritionDiaryMeal`, so
	/// logging twice into "Snack" yields two records; here they merge into one
	/// synthetic meal whose `dishes` (and thus macros/itemCount) are the union.
	/// Groups are ordered Breakfast → Lunch → Dinner → Snack, then any other
	/// names in first-seen order.
	var groupedMeals: [NutritionDiaryMeal] {
		let canonicalOrder = ["Breakfast", "Lunch", "Dinner", "Snack"]
		var order: [String] = []
		var groups: [String: [NutritionDiaryMeal]] = [:]
		for meal in loggedMeals {
			if groups[meal.name] == nil { order.append(meal.name) }
			groups[meal.name, default: []].append(meal)
		}

		let sortedNames = order.sorted { lhs, rhs in
			let li = canonicalOrder.firstIndex(of: lhs) ?? canonicalOrder.count
			let ri = canonicalOrder.firstIndex(of: rhs) ?? canonicalOrder.count
			if li != ri { return li < ri }
			return (order.firstIndex(of: lhs) ?? 0) < (order.firstIndex(of: rhs) ?? 0)
		}

		return sortedNames.map { name in
			let members = groups[name] ?? []
			let first = members[0]
			return NutritionDiaryMeal(
				id: name,
				name: name,
				diaryId: first.diaryId,
				createdAt: first.createdAt,
				updatedAt: first.updatedAt,
				dishes: members.flatMap(\.dishes)
			)
		}
	}
}

// MARK: - Meal slot

enum MealSlot {
	/// Best-guess meal name for a moment in the day, matching the four meal
	/// buckets the diary uses. Boundaries: 04–11 Breakfast, 11–16 Lunch,
	/// 16–21 Dinner, otherwise Snack.
	static func suggested(at date: Date = .now) -> String {
		switch Calendar.current.component(.hour, from: date) {
		case 4..<11: return "Breakfast"
		case 11..<16: return "Lunch"
		case 16..<21: return "Dinner"
		default: return "Snack"
		}
	}
}

// MARK: - Formatting

enum NutritionFormat {
	/// "1,614"
	static func integer(_ value: Double) -> String {
		let formatter = NumberFormatter()
		formatter.numberStyle = .decimal
		formatter.maximumFractionDigits = 0
		return formatter.string(from: NSNumber(value: value.rounded())) ?? String(Int(value))
	}

	/// "6.2 g" — drops the decimal when whole.
	static func grams(_ value: Double) -> String {
		if value.rounded() == value { return "\(Int(value)) g" }
		return String(format: "%.1f g", value)
	}

	/// Whole-number percentage of a target, clamped at 0. "38% of target"
	static func percent(_ value: Double, of target: Double) -> Int {
		guard target > 0 else { return 0 }
		return Int((value / target * 100).rounded())
	}

	/// "P 24 · C 31 · F 9"
	static func macroLine(p: Double, c: Double, f: Double) -> String {
		"P \(integer(p)) · C \(integer(c)) · F \(integer(f))"
	}
}

enum NutritionDate {
	private static func formatter(_ template: String) -> DateFormatter {
		let formatter = DateFormatter()
		formatter.locale = Locale(identifier: "en_US_POSIX")
		formatter.dateFormat = template
		return formatter
	}

	private static func parse(_ raw: String) -> Date? {
		let iso = ISO8601DateFormatter()
		iso.formatOptions = [.withFullDate]
		if let date = iso.date(from: raw) { return date }
		return formatter("yyyy-MM-dd").date(from: String(raw.prefix(10)))
	}

	/// "Thursday, 23 May"
	static func longDay(_ date: Date = Date()) -> String {
		formatter("EEEE, d MMM").string(from: date)
	}

	/// "23 May" from an API "yyyy-MM-dd" string; echoes the input if it won't parse.
	static func shortDay(_ raw: String) -> String {
		guard let date = parse(raw) else { return raw }
		return formatter("d MMM").string(from: date)
	}

	static func isToday(_ raw: String) -> Bool {
		guard let date = parse(raw) else { return false }
		return Calendar.current.isDateInToday(date)
	}
}
