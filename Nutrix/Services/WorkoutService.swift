//
//  WorkoutService.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//


import Foundation

struct WorkoutService {
	func createSession(date: String, startedAt: String? = nil) async throws -> WorkoutSession {
		try await api.post("/workout/sessions", WorkoutSessionCreatePayload(date: date, startedAt: startedAt))
	}

	func sessions(date: String? = nil) async throws -> [WorkoutSession] {
		if let date {
			return try await api.get("/workout/sessions?date=\(date)")
		}
		return try await api.get("/workout/sessions")
	}

	func session(id: String) async throws -> WorkoutSession {
		try await api.get("/workout/sessions/\(id)")
	}

	func updateSession(id: String, endedAt: String? = nil, notes: String? = nil) async throws -> WorkoutSession {
		try await api.patch("/workout/sessions/\(id)", WorkoutSessionUpdatePayload(endedAt: endedAt, notes: notes))
	}

	func deleteSession(id: String) async throws -> WorkoutSession {
		try await api.delete("/workout/sessions/\(id)")
	}

	func addExercise(sessionId: String, exerciseId: String) async throws -> WorkoutSessionExercise {
		try await api.post("/workout/sessions/\(sessionId)/exercises", SessionExerciseCreatePayload(exerciseId: exerciseId))
	}

	func removeExercise(sessionExerciseId: String) async throws -> WorkoutSessionExercise {
		try await api.delete("/workout/sessions/exercises/\(sessionExerciseId)")
	}

	func addSet(sessionExerciseId: String, reps: Int, weight: Double, weightUnit: WeightUnit) async throws -> WorkoutSet {
		try await api.post(
			"/workout/sessions/exercises/\(sessionExerciseId)/sets",
			SetCreatePayload(reps: reps, weight: weight, weightUnit: weightUnit)
		)
	}

	func updateSet(setId: String, reps: Int? = nil, weight: Double? = nil, weightUnit: WeightUnit? = nil) async throws -> WorkoutSet {
		try await api.patch("/workout/sessions/sets/\(setId)", SetUpdatePayload(reps: reps, weight: weight, weightUnit: weightUnit))
	}

	func removeSet(setId: String) async throws -> WorkoutSet {
		try await api.delete("/workout/sessions/sets/\(setId)")
	}

	func progress(exerciseId: String, range: String) async throws -> WorkoutProgress {
		try await api.get("/workout/progress/\(exerciseId)?range=\(range)")
	}
}
