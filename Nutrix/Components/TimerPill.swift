//
//  TimerPill.swift
//  Nutrix
//
//  Dark capsule showing elapsed session time with a slow-pulsing live dot.
//

import SwiftUI

struct TimerPill: View {
	var seconds: Int

	@State private var pulse = false

	var body: some View {
		HStack(spacing: 6) {
			Circle()
				.fill(Colors.white)
				.frame(width: 6, height: 6)
				.opacity(pulse ? 0.35 : 1)

			Text(WorkoutFormat.duration(seconds: seconds))
				.font(.manrope(.bold, size: 13))
				.monospacedDigit()
		}
		.foregroundStyle(Colors.white)
		.padding(.horizontal, 12)
		.padding(.vertical, 7)
		.background(Colors.black)
		.clipShape(Capsule())
		.onAppear {
			withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
				pulse = true
			}
		}
	}
}

#Preview {
	TimerPill(seconds: 2538).padding()
}
