//
//  WorkoutHomeView.swift
//  Nutrix
//
//  Workouts tab landing screen: next planned session, week-at-a-glance stats,
//  and the most recent completed sessions.
//

import SwiftUI

struct WorkoutHomeView: View {
	@State private var store = WorkoutStore.shared
	@State private var showSession = false
	@State private var showHistory = false

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 28) {
				header
				heroCard
				statsRow
				recentSection
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.toolbar(.hidden, for: .navigationBar)
		.task { await store.loadHistory() }
		.fullScreenCover(isPresented: $showSession) {
			ActiveWorkoutFlow()
		}
		.navigationDestination(isPresented: $showHistory) {
			WorkoutHistoryView()
		}
	}

	// MARK: Header

	private var todayLabel: String {
		Date.now.formatted(.dateTime.weekday(.wide).month().day())
	}

	private var header: some View {
		HStack(alignment: .firstTextBaseline) {
			VStack(alignment: .leading, spacing: 2) {
				NxText("Workouts", variant: .h1)
				NxText(todayLabel, variant: .bodySm, color: .muted)
			}
			Spacer()
			NxButton(
				variant: .tinted,
				size: .sm,
				label: "History",
				startIcon: "clock",
				action: { showHistory = true }
			)
		}
	}

	// MARK: Hero

	private var heroCard: some View {
		let upNext = WorkoutMock.upNext

		return VStack(alignment: .leading, spacing: 16) {
			NxText("Up next · \(upNext.weekday)", variant: .overline, color: .inverse)
				.opacity(0.5)

			VStack(alignment: .leading, spacing: 2) {
				NxText(upNext.titleTop, variant: .h1, color: .inverse)
				NxText(upNext.titleBottom, variant: .h1, color: .inverse)
			}

			NxText(upNext.carryOverNote, variant: .bodySm, color: .inverse)
				.opacity(0.6)

			startButton
				.padding(.top, 4)

			Button("Start an empty session") {
				start()
			}
			.font(.manrope(.semibold, size: 14))
			.foregroundStyle(Colors.white.opacity(0.6))
			.frame(maxWidth: .infinity)
			.buttonStyle(NxPressStyle())
		}
		.padding(24)
		.frame(maxWidth: .infinity, alignment: .leading)
		.background(Colors.surfaceDarker)
		.clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
	}

	private var startButton: some View {
		Button(action: start) {
			HStack(spacing: 8) {
				Image(systemName: "play.fill").font(.system(size: 15, weight: .bold))
				Text("Start workout").font(.manrope(.bold, size: 16))
			}
			.foregroundStyle(Colors.text)
			.frame(maxWidth: .infinity)
			.padding(.vertical, 16)
			.background(Colors.white)
			.clipShape(Capsule())
		}
		.buttonStyle(NxPressStyle())
	}

	// MARK: Stats

	private var statsRow: some View {
		HStack(spacing: 12) {
			StatTile(
				label: "Sessions",
				value: "\(store.sessionsThisWeek)",
				unit: "this week"
			)
			StatTile(
				label: "Volume",
				value: WorkoutFormat.compact(store.volumeThisWeekKg),
				unit: "kg lifted"
			)
			StatTile(
				label: "Streak",
				value: "\(WorkoutMock.streakWeeks)",
				unit: "weeks"
			)
		}
	}

	// MARK: Recent sessions

	private var recentSection: some View {
		VStack(alignment: .leading, spacing: 12) {
			HStack {
				NxText("Recent sessions", variant: .overline, color: .muted)
				Spacer()
				if !store.recentSessions.isEmpty {
					Button("See all") { showHistory = true }
						.font(.manrope(.semibold, size: 14))
						.foregroundStyle(Colors.textSecondary)
						.buttonStyle(NxPressStyle())
				}
			}

			if store.recentSessions.isEmpty {
				Card {
					NxText(
						"No sessions yet. Start a workout and it shows up here.",
						variant: .bodySm,
						color: .muted
					)
				}
			} else {
				ForEach(store.recentSessions) { session in
					Button { showHistory = true } label: {
						recentRow(session)
					}
					.buttonStyle(NxPressStyle())
				}
			}
		}
	}

	private func recentRow(_ session: WorkoutSession) -> some View {
		HStack(spacing: 12) {
			VStack(alignment: .leading, spacing: 4) {
				NxText(session.muscleFocus, variant: .body, weight: .semibold)
				NxText(session.recentMetaLine, variant: .bodySm, color: .muted)
			}
			Spacer(minLength: 8)
			Image(systemName: "chevron.right")
				.font(.system(size: 14, weight: .semibold))
				.foregroundStyle(Colors.textMuted)
		}
		.padding(16)
		.frame(maxWidth: .infinity, alignment: .leading)
		.background(Colors.white)
		.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
		.overlay {
			RoundedRectangle(cornerRadius: 14, style: .continuous)
				.stroke(Colors.separator, lineWidth: 1)
		}
	}

	// MARK: Actions

	private func start() {
		Task {
			await store.startSession()
			if store.activeSession != nil { showSession = true }
		}
	}
}

/// Hosts the active session and swaps to the summary once it is finished.
struct ActiveWorkoutFlow: View {
	@Environment(\.dismiss) private var dismiss
	@State private var summary: WorkoutSession?

	var body: some View {
		if let summary {
			SessionSummaryView(
				session: summary,
				onDone: { dismiss() },
				onViewHistory: { dismiss() }
			)
		} else {
			WorkoutSessionView(
				onFinish: { summary = $0 },
				onClose: { dismiss() }
			)
		}
	}
}

#Preview {
	NavigationStack { WorkoutHomeView() }
}
