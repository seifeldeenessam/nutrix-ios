//
//  AuthStore.swift
//  Nutrix
//
//  Ports apps/mobile/src/stores/auth.ts (Zustand + persist) to an
//  @Observable store. Tokens + user are persisted to UserDefaults.
//  (The RN app used SecureStore/Keychain; this mock uses UserDefaults.)
//

import Foundation
import Observation

enum StorageKeys {
	static let access = "nutrix.access"
	static let refresh = "nutrix.refresh"
	static let user = "nutrix.user"
}

@Observable
final class AuthStore {
    static let shared = AuthStore()

    private(set) var access: String?
    private(set) var refresh: String?
    private(set) var user: User?

    init() {
        let defaults = UserDefaults.standard
        access = defaults.string(forKey: StorageKeys.access)
        refresh = defaults.string(forKey: StorageKeys.refresh)
        if let data = defaults.data(forKey: StorageKeys.user) {
            user = try? JSONDecoder().decode(User.self, from: data)
        }
    }

    var isAuthenticated: Bool { access != nil }

    func setSession(access: String, refresh: String) {
        self.access = access
        self.refresh = refresh
        let defaults = UserDefaults.standard
        defaults.set(access, forKey: StorageKeys.access)
        defaults.set(refresh, forKey: StorageKeys.refresh)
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
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: StorageKeys.access)
        defaults.removeObject(forKey: StorageKeys.refresh)
        defaults.removeObject(forKey: StorageKeys.user)
    }
}
