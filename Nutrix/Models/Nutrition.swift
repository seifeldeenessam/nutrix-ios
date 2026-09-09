//
//  Nutrition.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

enum RestrictionKind: String, Codable, CaseIterable {
	case glutenFree = "GLUTEN_FREE"
	case lactoseIntolerance = "LACTOSE_INTOLERANCE"
	case nutAllergy = "NUT_ALLERGY"
	case shellfishAllergy = "SHELLFISH_ALLERGY"
	case eggAllergy = "EGG_ALLERGY"
	case soyAllergy = "SOY_ALLERGY"
	case diabetic = "DIABETIC"
	case kidneyDisease = "KIDNEY_DISEASE"
}

enum IngredientUnit: String, Codable, CaseIterable {
	case gram = "GRAM"
	case milliliter = "MILLILITER"
	case liter = "LITER"
	case ounce = "OUNCE"
	case tablespoon = "TABLESPOON"
	case teaspoon = "TEASPOON"
	case cup = "CUP"
	case piece = "PIECE"
	case pack = "PACK"
}

enum SupplementUnit: String, Codable, CaseIterable {
	case milligram = "MILLIGRAM"
	case microgram = "MICROGRAM"
	case iu = "IU"
}

enum WaterUnit: String, Codable, CaseIterable {
	case milliliter = "MILLILITER"
	case ounce = "OUNCE"
}

struct Nutrition: Identifiable, Codable, Equatable {
	var id: String
	var restrictions: [RestrictionKind]
	var customerId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionGoal: Identifiable, Codable, Equatable {
	var id: String
	var targetCalories: Int
	var targetProtein: Int
	var targetCarbohydrates: Int
	var targetFats: Int
	var targetWaterIntake: Int?
	var nutritionId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionDiary: Identifiable, Codable, Equatable {
	var id: String
	var date: String
	var nutritionId: String
	var createdAt: String
	var updatedAt: String
	var meals: [NutritionDiaryMeal]
	var supplements: [NutritionDiarySupplement]
	var waters: [NutritionDiaryWater]
}

struct NutritionDiaryMeal: Identifiable, Codable, Equatable {
	var id: String
	var name: String
	var diaryId: String
	var createdAt: String
	var updatedAt: String
	var dishes: [NutritionDiaryMealDish]
}

struct NutritionDiaryMealDish: Identifiable, Codable, Equatable {
	var id: String
	var name: String
	var mealId: String
	var createdAt: String
	var updatedAt: String
	var ingredients: [NutritionDiaryMealDishIngredient]
}

struct NutritionDiaryMealDishIngredient: Identifiable, Codable, Equatable {
	var id: String
	var name: String
	var calories: Int
	var protein: Int
	var carbohydrates: Int
	var fats: Int
	var quantity: Double
	var unit: IngredientUnit
	var dishId: String
	var createdAt: String
	var updatedAt: String
	var foodId: String? = nil
}

struct NutritionDiarySupplement: Identifiable, Codable, Equatable {
	var id: String
	var name: String
	var quantity: Double
	var unit: SupplementUnit
	var diaryId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionDiaryWater: Identifiable, Codable, Equatable {
	var id: String
	var amount: Double
	var unit: WaterUnit
	var diaryId: String
	var createdAt: String
}

struct WaterLogPayload: Encodable {
	var amount: Double
	var unit: WaterUnit
}

struct SupplementLogPayload: Encodable {
	var name: String
	var quantity: Double
	var unit: SupplementUnit
}

struct FoodMacros: Codable, Equatable {
	var calories: Double
	var protein: Double
	var carbohydrates: Double
	var fats: Double
}

struct FoodServing: Codable, Equatable, Identifiable {
	var label: String
	var grams: Double
	var id: String { label }
}

/// One row in the food database. Macros are per 100 g; callers scale by serving.
struct FoodResult: Identifiable, Codable, Equatable {
	var id: String
	var name: String
	var source: String
	var verified: Bool
	var confidence: Double?
	var assumptions: String?
	var per100g: FoodMacros
	var servings: [FoodServing]
}

struct FoodSearchResponse: Codable, Equatable {
	var results: [FoodResult]
	var canGenerate: Bool
}

/// Body for logging a diary ingredient. Values are the absolute snapshot for the
/// chosen serving; `foodId` links back to the catalog row it came from.
struct IngredientLogPayload: Encodable {
	var name: String
	var calories: Int
	var protein: Int
	var carbohydrates: Int
	var fats: Int
	var quantity: Double
	var unit: IngredientUnit
	var foodId: String?
}

struct NutritionDaySummary: Codable, Equatable {
	var date: String
	var calories: Int
	var protein: Int
	var carbohydrates: Int
	var fats: Int
	var water: Double
	var goal: NutritionGoal
}

struct NutritionGoalUpdatePayload: Encodable {
	var targetCalories: Int?
	var targetProtein: Int?
	var targetCarbohydrates: Int?
	var targetFats: Int?
	var targetWaterIntake: Int?
}

// MARK: - Saved dish templates

/// A reusable dish the customer saved. Wire-identical to a diary dish minus the
/// meal linkage; the API only ever returns these from `/nutrition/dishes`.
struct DishTemplate: Identifiable, Codable, Equatable {
	var id: String
	var name: String
	var ingredients: [NutritionDiaryMealDishIngredient]
	var createdAt: String
	var updatedAt: String
}

/// One food the user has dialed in but not yet logged or saved. Lives only in
/// view state (the Add Food tray, the dish editor).
struct IngredientDraft: Identifiable, Equatable {
	var id = UUID()
	var name: String
	var calories: Int
	var protein: Int
	var carbohydrates: Int
	var fats: Int
	var quantity: Double
	var unit: IngredientUnit
	var foodId: String?

	var asPayload: IngredientLogPayload {
		IngredientLogPayload(
			name: name,
			calories: calories,
			protein: protein,
			carbohydrates: carbohydrates,
			fats: fats,
			quantity: quantity,
			unit: unit,
			foodId: foodId
		)
	}
}

struct DishTemplatePayload: Encodable {
	var name: String
	var ingredients: [IngredientLogPayload]
}

struct LogDishPayload: Encodable {
	var mealName: String
	var templateId: String?
	var dishName: String?
	var ingredients: [IngredientLogPayload]?
	var multiplier: Double?
}
