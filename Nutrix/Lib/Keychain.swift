//
//  Keychain.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import Foundation
import Security

enum Keychain {
	static func set(_ value: String, for key: String) {
		let data = Data(value.utf8)
		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrAccount as String: key,
		]
		
		SecItemDelete(query as CFDictionary)
		
		var attributes = query
		
		attributes[kSecValueData as String] = data
		attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
		
		SecItemAdd(attributes as CFDictionary, nil)
	}

	static func string(for key: String) -> String? {
		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrAccount as String: key,
			kSecReturnData as String: true,
			kSecMatchLimit as String: kSecMatchLimitOne,
		]
		
		var result: AnyObject?
		
		guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
			let data = result as? Data,
			let value = String(data: data, encoding: .utf8)
		else { return nil }
		
		return value
	}

	static func remove(_ key: String) {
		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrAccount as String: key,
		]
		
		SecItemDelete(query as CFDictionary)
	}
}
