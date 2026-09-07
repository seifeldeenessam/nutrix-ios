//
//  RestTimerBar.swift
//  Nutrix
//
//  Floating dark bar that counts a rest interval down after a set is logged.
//  Purely local — it owns its own ticking timer and reports add-time / skip.
//

import Combine
import SwiftUI

struct RestTimerBar: View {
	var contextLabel: String
	var total: Int
	var onAddTime: () -> Void
	var onSkip: () -> Void

	@State private var remaining: Int

	private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

	init(
		contextLabel: String,
		total: Int,
		remaining: Int? = nil,
		onAddTime: @escaping () -> Void,
		onSkip: @escaping () -> Void
	) {
		self.contextLabel = contextLabel
		self.total = total
		self.onAddTime = onAddTime
		self.onSkip = onSkip
		_remaining = State(initialValue: remaining ?? total)
	}

	private var progress: Double {
		guard total > 0 else { return 0 }
		return Double(remaining) / Double(total)
	}

	var body: some View {
		HStack(spacing: 14) {
			ring

			VStack(alignment: .leading, spacing: 2) {
				HStack(spacing: 8) {
					NxText("REST", variant: .overline, color: .inverse)
					Text(WorkoutFormat.duration(seconds: max(0, remaining)))
						.font(.manrope(.bold, size: 15))
						.monospacedDigit()
						.foregroundStyle(Colors.white)
				}
				NxText(contextLabel, variant: .caption, color: .subtle)
			}

			Spacer(minLength: 8)

			Button {
				remaining += 30
				onAddTime()
			} label: {
				Text("+30s")
					.font(.manrope(.semibold, size: 13))
					.foregroundStyle(Colors.white)
					.padding(.horizontal, 10)
					.padding(.vertical, 6)
					.background(Colors.white.opacity(0.14))
					.clipShape(Capsule())
			}
			.buttonStyle(NxPressStyle())

			Button("Skip", action: onSkip)
				.font(.manrope(.semibold, size: 13))
				.foregroundStyle(Colors.white.opacity(0.7))
				.buttonStyle(NxPressStyle())
		}
		.padding(.horizontal, 16)
		.padding(.vertical, 12)
		.background(Colors.surfaceDarker)
		.clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
		.shadow(color: Color(hex: "0A0A0A").opacity(0.25), radius: 16, x: 0, y: 6)
		.onReceive(ticker) { _ in
			guard remaining > 0 else {
				onSkip()
				return
			}
			remaining -= 1
		}
	}

	private var ring: some View {
		ZStack {
			Circle().stroke(Colors.white.opacity(0.2), lineWidth: 3)
			Circle()
				.trim(from: 0, to: progress)
				.stroke(Colors.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
				.rotationEffect(.degrees(-90))
				.animation(.linear(duration: 1), value: remaining)
		}
		.frame(width: 26, height: 26)
	}
}

#Preview {
	RestTimerBar(
		contextLabel: "Bench press · set 3",
		total: 90,
		remaining: 64,
		onAddTime: {},
		onSkip: {}
	)
	.padding(24)
	.background(Colors.backgroundAlt)
}
