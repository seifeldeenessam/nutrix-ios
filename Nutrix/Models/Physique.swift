//
//  Physique.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

enum PhysiqueGoalKind: String, Codable, CaseIterable {
	case loseWeight = "LOSE_WEIGHT"
	case gainWeight = "GAIN_WEIGHT"
	case maintainWeight = "MAINTAIN_WEIGHT"
	case improveEndurance = "IMPROVE_ENDURANCE"
}

struct Physique: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
	var id: String
	var customerId: String
	var createdAt: String
	var updatedAt: String

	// ============================================
	// RELATION FIELDS
	// ============================================
	var customer: Customer
	var goal: PhysiqueGoal?
}

struct PhysiqueGoal: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
	var id: String
	var kind: PhysiqueGoalKind
	var targetWeight: Float
	var targetBodyFatPercentage: Float?
	var targetWaistCircumference: Float?
	var physiqueId: String
	var createdAt: String
	var updatedAt: String
}
