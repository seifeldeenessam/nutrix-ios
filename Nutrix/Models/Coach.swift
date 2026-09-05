//
//  Coach.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

struct Coach: Identifiable, Codable, Equatable {
	// ============================================
	// PROPERTIES
	// ============================================
	var id: String
	var userId: String
	var createdAt: String
	var updatedAt: String
}

struct CoachCreatePayload: Codable {
	var userId: String
}
