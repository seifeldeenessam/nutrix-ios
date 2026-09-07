//
//  WorkoutStore.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation
import Observation

@Observable
final class WorkoutStore {
	static let shared = WorkoutStore()

	private(set) var activeSession: WorkoutSession?
	private(set) var history: [WorkoutSession] = []
	private(set) var lastFinishedSession: WorkoutSession?
	private(set) var progress: WorkoutProgress?
	private(set) var isLoading = false
	private(set) var errorMessage: String?

	/// Completed sessions, newest first.
	var completedSessions: [WorkoutSession] {
		history
			.filter { $0.isComplete && !$0.exercises.isEmpty }
			.sorted { $0.sortDate > $1.sortDate }
	}

	/// The three most recent completed sessions for the home screen.
	var recentSessions: [WorkoutSession] { Array(completedSessions.prefix(3)) }

	private var thisWeekSessions: [WorkoutSession] {
		let calendar = Calendar(identifier: .gregorian)
		guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else { return [] }
		return completedSessions.filter { $0.sortDate >= weekStart }
	}

	var sessionsThisWeek: Int { thisWeekSessions.count }

	var volumeThisWeekKg: Double { thisWeekSessions.reduce(0) { $0 + $1.totalVolumeKg } }

	private let workoutService = WorkoutService()

	private var todayISODate: String {
		let calendar = Calendar(identifier: .gregorian)
		let startOfDay = calendar.startOfDay(for: Date())
		return ISO8601DateFormatter().string(from: startOfDay)
	}

	func startSession() async {
		isLoading = true
		errorMessage = nil
		do {
			activeSession = try await workoutService.createSession(date: todayISODate)
		} catch {
			errorMessage = error.localizedDescription
		}
		isLoading = false
	}

	func refreshActiveSession() async {
		guard let sessionId = activeSession?.id else { return }
		do {
			activeSession = try await workoutService.session(id: sessionId)
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	@discardableResult
	func finishActiveSession() async -> WorkoutSession? {
		guard let sessionId = activeSession?.id else { return nil }
		do {
			let finished = try await workoutService.updateSession(id: sessionId, endedAt: ISO8601DateFormatter().string(from: Date()))
			lastFinishedSession = finished
			activeSession = nil
			await loadHistory()
			return finished
		} catch {
			errorMessage = error.localizedDescription
			return nil
		}
	}

	func loadHistory() async {
		do {
			history = try await workoutService.sessions()
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func loadProgress(exerciseId: String, range: String) async {
		do {
			progress = try await workoutService.progress(exerciseId: exerciseId, range: range)
		} catch {
			errorMessage = error.localizedDescription
		}
	}
}
