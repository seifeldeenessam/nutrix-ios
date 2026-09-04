//
//  Customer.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

enum CustomerGender: String, Codable, CaseIterable {
	case male = "MALE"
	case female = "FEMALE"
}

enum CustomerActivityLevel: String, Codable, CaseIterable {
	case sedentary = "SEDENTARY"
	case lightlyActive = "LIGHTLY_ACTIVE"
	case moderatelyActive = "MODERATELY_ACTIVE"
	case veryActive = "VERY_ACTIVE"
}

struct Customer: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var height: Double
	var weight: Double
	var bmi: Double
	var birthdate: String
	var gender: CustomerGender
	var activityLevel: CustomerActivityLevel
	var latitude: Double?
	var longitude: Double?
	var userId: String
	var createdAt: String
	var updatedAt: String
}

struct CustomerCreatePayload: Codable {
	struct CustomerInput: Codable {
		var height: Double
		var weight: Double
		var bmi: Double
		var birthdate: String
		var gender: CustomerGender
		var activityLevel: CustomerActivityLevel
		var latitude: Double?
		var longitude: Double?
		var userId: String
	}

	struct NutritionInput: Codable {
		var targetCalories: Double
		var targetProtein: Double
		var targetFats: Double
		var targetCarbohydrates: Double
	}

	struct PhysiqueInput: Codable {
		var kind: PhysiqueGoalKind
		var targetWeight: Double
	}

	var customer: CustomerInput
	var nutrition: NutritionInput
	var physique: PhysiqueInput
}
