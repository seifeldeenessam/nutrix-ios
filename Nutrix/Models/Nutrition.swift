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
	// ============================================
	// PROPERTIES
	// ============================================
	var id: String
	var restrictions: [RestrictionKind]
	var customerId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionGoal: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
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
	// ============================================
	// PROPERTIES
	// ============================================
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
	// ============================================
	// PROPERTIES
	// ============================================
	var id: String
	var name: String
	var diaryId: String
	var createdAt: String
	var updatedAt: String
	var dishes: [NutritionDiaryMealDish]
}

struct NutritionDiaryMealDish: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
	var id: String
	var name: String
	var mealId: String
	var createdAt: String
	var updatedAt: String
	var ingredients: [NutritionDiaryMealDishIngredient]
}

struct NutritionDiaryMealDishIngredient: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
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
}

struct NutritionDiarySupplement: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
	var id: String
	var name: String
	var quantity: Double
	var unit: SupplementUnit
	var diaryId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionDiaryWater: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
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

struct FoodSearchResult: Codable, Equatable {
	var name: String
	var calories: Int
	var protein: Int
	var carbohydrates: Int
	var fats: Int
	var quantity: Double
	var unit: IngredientUnit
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
