//
//  RegisterService.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

struct RegisterService {
	/// POST /register/customer — creates a customer profile for the signed-in user.
	func customer(_ payload: CustomerCreatePayload) async throws -> Customer {
		try await api.post("/register/customer", payload)
	}
}
