//
//  Session.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

struct InitiatePayload: Codable {
	var email: String
}

struct InitiateResponse: Codable {
	var verificationId: String
}

struct VerifyPayload: Codable {
	var verificationId: String
	var email: String
	var name: String?
	var verificationCode: String
}

struct Session: Codable, Equatable {
	var access: String
	var refresh: String
	var user: User
}

struct RefreshPayload: Codable {
	var refresh: String
}
