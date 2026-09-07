//
//  Workout.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//


import Foundation

enum MuscleGroup: String, Codable, CaseIterable {
	case chest = "CHEST"
	case back = "BACK"
	case shoulders = "SHOULDERS"
	case biceps = "BICEPS"
	case triceps = "TRICEPS"
	case legs = "LEGS"
	case glutes = "GLUTES"
	case core = "CORE"
	case fullBody = "FULL_BODY"

	var label: String {
		switch self {
		case .chest: return "Chest"
		case .back: return "Back"
		case .shoulders: return "Shoulders"
		case .biceps: return "Biceps"
		case .triceps: return "Triceps"
		case .legs: return "Legs"
		case .glutes: return "Glutes"
		case .core: return "Core"
		case .fullBody: return "Full Body"
		}
	}
}

enum Equipment: String, Codable, CaseIterable {
	case barbell = "BARBELL"
	case dumbbell = "DUMBBELL"
	case machine = "MACHINE"
	case cable = "CABLE"
	case bodyweight = "BODYWEIGHT"
	case kettlebell = "KETTLEBELL"
	case band = "BAND"
}

enum WeightUnit: String, Codable, CaseIterable {
	case kilogram = "KILOGRAM"
	case pound = "POUND"
}

struct Exercise: Identifiable, Codable, Equatable, Hashable {
	var id: String
	var name: String
	var muscleGroup: MuscleGroup
	var equipment: Equipment?
}

struct WorkoutSet: Identifiable, Codable, Equatable {
	var id: String
	var order: Int
	var reps: Int
	var weight: Double
	var weightUnit: WeightUnit
	var sessionExerciseId: String
}

struct WorkoutSessionExercise: Identifiable, Codable, Equatable {
	var id: String
	var order: Int
	var sessionId: String
	var exerciseId: String
	var exercise: Exercise
	var sets: [WorkoutSet]
}

struct WorkoutSession: Identifiable, Codable, Equatable {
	var id: String
	var date: String
	var startedAt: String?
	var endedAt: String?
	var notes: String?
	var customerId: String
	var exercises: [WorkoutSessionExercise]
}

struct WorkoutSessionCreatePayload: Encodable {
	var date: String
	var startedAt: String?
}

struct WorkoutSessionUpdatePayload: Encodable {
	var endedAt: String?
	var notes: String?
}

struct SessionExerciseCreatePayload: Encodable {
	var exerciseId: String
}

struct SetCreatePayload: Encodable {
	var reps: Int
	var weight: Double
	var weightUnit: WeightUnit
}

struct SetUpdatePayload: Encodable {
	var reps: Int?
	var weight: Double?
	var weightUnit: WeightUnit?
}

struct WorkoutVolumePoint: Codable, Equatable {
	var date: String
	var volume: Double
}

struct WorkoutProgress: Codable, Equatable {
	var bestWeight: Double
	var bestReps: Int
	var volumeTrend: [WorkoutVolumePoint]
}
