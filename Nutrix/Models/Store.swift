//
//  Store.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

struct Store: Identifiable, Codable, Equatable {
	// ============================================
	// PRIMARY KEY
	// ============================================
	var id: String

	// ============================================
	// OWN FIELDS
	// ============================================
	var userId: String
	var createdAt: String
	var updatedAt: String
}


struct StoreCreatePayload: Codable {
	var userId: String
}
