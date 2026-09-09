//
//  AuthStore.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation
import Observation

enum StorageKeys {
	static let access = "nutrix.access"
	static let refresh = "nutrix.refresh"
	static let user = "nutrix.user"
}

@MainActor
@Observable
final class AuthStore {
	static let shared = AuthStore()

	private(set) var access: String?
	private(set) var refresh: String?
	private(set) var user: User?

	private init() {
		let defaults = UserDefaults.standard

		access = Keychain.string(for: StorageKeys.access)
		refresh = Keychain.string(for: StorageKeys.refresh)

		if let data = defaults.data(forKey: StorageKeys.user) {
			user = try? JSONDecoder().decode(User.self, from: data)
		}
	}

	var isAuthenticated: Bool { access != nil }

	func setSession(access: String, refresh: String) {
		self.access = access
		self.refresh = refresh

		Keychain.set(access, for: StorageKeys.access)
		Keychain.set(refresh, for: StorageKeys.refresh)
	}

	func setUser(_ user: User?) {
		self.user = user
		let defaults = UserDefaults.standard
		if let user, let data = try? JSONEncoder().encode(user) {
			defaults.set(data, forKey: StorageKeys.user)
		} else {
			defaults.removeObject(forKey: StorageKeys.user)
		}
	}

	func clearSession() {
		access = nil
		refresh = nil
		user = nil

		// Remove session from Keychain
		Keychain.remove(StorageKeys.access)
		Keychain.remove(StorageKeys.refresh)

		// Remove user from UserDefaults
		let defaults = UserDefaults.standard
		defaults.removeObject(forKey: StorageKeys.user)
	}
}
