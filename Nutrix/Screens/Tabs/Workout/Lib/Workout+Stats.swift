//
//  Workout+Stats.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//
//  Client-side derivations over workout models: volume, top sets, durations,
//  1RM estimates, and the date/weight formatting the workout screens share.
//

import Foundation

// MARK: - Set / exercise / session math

extension WorkoutSet {
	/// Weight converted into the requested display unit.
	func weight(in unit: WeightUnit) -> Double {
		guard unit != weightUnit else { return weight }
		return weightUnit == .kilogram ? weight * 2.20462 : weight / 2.20462
	}

	/// reps × weight, normalised to kilograms so totals stay comparable.
	var volumeKg: Double {
		let kg = weightUnit == .kilogram ? weight : weight / 2.20462
		return Double(reps) * kg
	}
}

extension WorkoutSessionExercise {
	var volumeKg: Double { sets.reduce(0) { $0 + $1.volumeKg } }

	var setCount: Int { sets.count }

	/// Heaviest set, breaking ties on reps.
	var topSet: WorkoutSet? {
		sets.max {
			$0.weight == $1.weight ? $0.reps < $1.reps : $0.weight < $1.weight
		}
	}
}

extension WorkoutSession {
	var isComplete: Bool { endedAt != nil }

	var liftCount: Int { exercises.count }

	var setCount: Int { exercises.reduce(0) { $0 + $1.setCount } }

	var totalVolumeKg: Double { exercises.reduce(0) { $0 + $1.volumeKg } }

	var startDate: Date? { WorkoutDate.parse(startedAt) ?? WorkoutDate.parse(date) }

	var endDate: Date? { WorkoutDate.parse(endedAt) }

	/// Whole minutes between start and end; nil until both timestamps exist.
	var durationMinutes: Int? {
		guard let start = WorkoutDate.parse(startedAt), let end = endDate else { return nil }
		return max(0, Int(end.timeIntervalSince(start) / 60))
	}

	var sortDate: Date { startDate ?? .distantPast }

	/// "Chest · Shoulders" — the session's top two muscle groups, in the order
	/// they first appear. Falls back to "Workout" when nothing is logged.
	var muscleFocus: String {
		var ordered: [MuscleGroup] = []
		for group in exercises.map(\.exercise.muscleGroup) where !ordered.contains(group) {
			ordered.append(group)
		}
		let labels = ordered.prefix(2).map(\.label)
		return labels.isEmpty ? "Workout" : labels.joined(separator: " · ")
	}

	/// "Tue 21 May · 5 lifts · 52 min · 6,140 kg"
	var recentMetaLine: String {
		var parts: [String] = []
		if let date = startDate { parts.append(WorkoutDate.shortDay(date)) }
		parts.append("\(liftCount) lift\(liftCount == 1 ? "" : "s")")
		if let minutes = durationMinutes { parts.append("\(minutes) min") }
		parts.append("\(WorkoutFormat.integer(totalVolumeKg)) kg")
		return parts.joined(separator: " · ")
	}
}

// MARK: - Estimated one-rep max

enum OneRepMax {
	/// Epley: weight × (1 + reps / 30). Returns 0 for empty input.
	static func epley(weight: Double, reps: Int) -> Double {
		guard weight > 0, reps > 0 else { return 0 }
		return weight * (1 + Double(reps) / 30)
	}
}

// MARK: - Formatting

enum WorkoutDate {
	static func parse(_ raw: String?) -> Date? {
		guard let raw, !raw.isEmpty else { return nil }
		let withFraction = ISO8601DateFormatter()
		withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
		if let date = withFraction.date(from: raw) { return date }
		let plain = ISO8601DateFormatter()
		plain.formatOptions = [.withInternetDateTime]
		if let date = plain.date(from: raw) { return date }
		let dateOnly = ISO8601DateFormatter()
		dateOnly.formatOptions = [.withFullDate]
		return dateOnly.date(from: raw)
	}

	private static func formatter(_ template: String) -> DateFormatter {
		let formatter = DateFormatter()
		formatter.locale = Locale(identifier: "en_US_POSIX")
		formatter.dateFormat = template
		return formatter
	}

	/// "Tue 21 May"
	static func shortDay(_ date: Date) -> String { formatter("EEE d MMM").string(from: date) }

	/// "THU 23 MAY"
	static func sectionDay(_ date: Date) -> String { formatter("EEE d MMM").string(from: date).uppercased() }

	/// "Thursday, 23 May"
	static func longDay(_ date: Date) -> String { formatter("EEEE, d MMM").string(from: date) }

	/// "18:04"
	static func clock(_ date: Date) -> String { formatter("HH:mm").string(from: date) }
}

enum WorkoutFormat {
	/// "5,460"
	static func integer(_ value: Double) -> String {
		let formatter = NumberFormatter()
		formatter.numberStyle = .decimal
		formatter.maximumFractionDigits = 0
		return formatter.string(from: NSNumber(value: value)) ?? String(Int(value))
	}

	/// "21.3k" above 10k, otherwise the plain grouped integer.
	static func compact(_ value: Double) -> String {
		guard value >= 10_000 else { return integer(value) }
		let thousands = value / 1_000
		return String(format: "%.1fk", thousands)
	}

	/// "48:12" from a whole number of seconds.
	static func duration(seconds: Int) -> String {
		let minutes = seconds / 60
		let secs = seconds % 60
		return String(format: "%d:%02d", minutes, secs)
	}

	/// "51m" — coarse minute count for list summaries.
	static func minutes(_ minutes: Int) -> String { "\(minutes)m" }

	/// "82.5 kg" / "80 kg" — drops the decimal when it is a whole number.
	static func weight(_ value: Double, unit: WeightUnit) -> String {
		let suffix = unit == .kilogram ? "kg" : "lb"
		if value.rounded() == value {
			return "\(Int(value)) \(suffix)"
		}
		return String(format: "%.1f %@", value, suffix)
	}

	/// "8 × 82.5 kg"
	static func setSummary(reps: Int, weight value: Double, unit: WeightUnit) -> String {
		"\(reps) × \(weight(value, unit: unit))"
	}
}
