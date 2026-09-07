//
//  WorkoutMockData.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//
//  Placeholder content for workout UI that has no backend yet. Every value
//  here is faked so the screens read like the design while the API catches up.
//
//  TODO(api): replace each section with a real endpoint —
//    - upNext          → routine / "next planned session" service
//    - streakWeeks     → training-streak aggregate
//    - lastLogged      → per-exercise "most recent set" lookup
//    - prHistory       → personal-record history with deltas
//

import Foundation

enum WorkoutMock {

	// MARK: Up next (home hero)

	struct UpNext {
		var weekday: String
		var titleTop: String
		var titleBottom: String
		var carryOverNote: String
	}

	static let upNext = UpNext(
		weekday: "Thursday",
		titleTop: "Push day",
		titleBottom: "Chest & shoulders",
		carryOverNote: "6 lifts carried over from last Friday"
	)

	// MARK: Streak (home stat)

	static let streakWeeks = 4

	// MARK: Last-logged summary, keyed by exercise name

	private static let lastLogged: [String: String] = [
		"Barbell Bench Press": "8 × 82.5 kg",
		"Incline Dumbbell Press": "10 × 26 kg",
		"Cable Chest Fly": "12 × 15 kg",
		"Push-Up": "20 reps",
		"Cable Lateral Raise": "15 × 12 kg",
		"Triceps Rope Pushdown": "12 × 30 kg",
		"Barbell Row": "8 × 80 kg",
		"Lat Pulldown": "10 × 65 kg",
		"Dumbbell Curl": "12 × 14 kg",
		"Back Squat": "5 × 110 kg"
	]

	static func lastLogged(for exerciseName: String) -> String? {
		lastLogged[exerciseName]
	}

	// MARK: Personal-record deltas, keyed by exercise name

	struct PRNote {
		var line: String        // "82.5 kg × 8 — up 5 kg from 9 May"
		var deltaContext: String // "up 5 kg from 9 May"
	}

	private static let prHistory: [String: PRNote] = [
		"Barbell Bench Press": PRNote(
			line: "82.5 kg × 8 — up 5 kg from 9 May",
			deltaContext: "up 5 kg from 9 May"
		)
	]

	static func prNote(for exerciseName: String) -> PRNote? {
		prHistory[exerciseName]
	}

	// MARK: Progress-screen extras

	static let bestWeightDelta = "+5.0 kg vs 9 May"
	static let bestRepsContext = "at 60 kg · 23 Apr"
	static let volumeTrendDelta = "+12%"
}
