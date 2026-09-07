//
//  UserService.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

struct UserService {
	/// GET /users — the currently authenticated user, if any.
	func get() async throws -> User? {
		try await api.get("/users")
	}
}
