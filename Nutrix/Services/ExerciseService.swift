//
//  ExerciseService.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation

struct ExerciseService {
	func search(query: String? = nil, muscleGroup: MuscleGroup? = nil) async throws -> [Exercise] {
		var path = "/exercises"
		var params: [String] = []
		if let query, !query.isEmpty { params.append("search=\(query)") }
		if let muscleGroup { params.append("muscleGroup=\(muscleGroup.rawValue)") }
		if !params.isEmpty { path += "?" + params.joined(separator: "&") }
		return try await api.get(path)
	}
}
