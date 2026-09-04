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

struct Nutrition: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var restrictions: [RestrictionKind]
	var customerId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionGoal: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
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
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var date: String
	var nutritionId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionDiaryMeal: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var name: String
	var diaryId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionDiaryMealDish: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var name: String
	var mealId: String
	var createdAt: String
	var updatedAt: String
}

struct NutritionDiaryMealDishIngredient: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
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
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var name: String
	var quantity: Double
	var unit: SupplementUnit
	var diaryId: String
	var createdAt: String
	var updatedAt: String
}
