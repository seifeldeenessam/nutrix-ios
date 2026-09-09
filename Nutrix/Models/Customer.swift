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
	var id: String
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
	struct UserInput: Codable {
		var id: String
		var name: String
	}

	struct CustomerInput: Codable {
		var height: Double
		var weight: Double
		var bmi: Double
		var birthdate: String
		var gender: CustomerGender
		var activityLevel: CustomerActivityLevel
		var latitude: Double?
		var longitude: Double?
	}

	struct PhysiqueInput: Codable {
		var kind: PhysiqueGoalKind
		var targetWeight: Double
	}

	var user: UserInput
	var customer: CustomerInput
	var physique: PhysiqueInput
}
