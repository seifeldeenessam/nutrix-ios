import Foundation
import Observation

@Observable
final class WorkoutStore {
	static let shared = WorkoutStore()

	private(set) var activeSession: WorkoutSession?
	private(set) var history: [WorkoutSession] = []
	private(set) var progress: WorkoutProgress?
	private(set) var isLoading = false
	private(set) var errorMessage: String?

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

	func finishActiveSession() async {
		guard let sessionId = activeSession?.id else { return }
		do {
			activeSession = try await workoutService.updateSession(id: sessionId, endedAt: ISO8601DateFormatter().string(from: Date()))
			await loadHistory()
		} catch {
			errorMessage = error.localizedDescription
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
