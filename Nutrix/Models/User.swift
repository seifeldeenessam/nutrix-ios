//
//  User.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

enum UserRole: String, Codable, CaseIterable {
	case admin = "ADMIN"
	case customer = "CUSTOMER"
	case gym = "GYM"
	case coach = "COACH"
	case store = "STORE"
}

struct User: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var name: String
	var email: String
	var username: String
	var role: UserRole
	var avatar: String?
	var createdAt: String
	var updatedAt: String

	// ============================================
	// RELATION FIELDS
	// ============================================
	var admin: Admin?
	var customer: Customer?
	var gym: Gym?
	var store: Store?
	var coach: Coach?
}
