//
//  AuthService.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

/// Passwordless auth: POST /auth/initiate, POST /auth/verify, POST /auth/refresh.
struct AuthService {
	func initiate(_ payload: InitiatePayload) async throws -> InitiateResponse {
		try await api.post("/auth/initiate", payload)
	}

	func verify(_ payload: VerifyPayload) async throws -> Session {
		try await api.post("/auth/verify", payload)
	}

	func refresh(_ payload: RefreshPayload) async throws -> Session {
		try await api.post("/auth/refresh", payload)
	}
}
