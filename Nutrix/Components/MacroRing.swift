//
//  MacroRing.swift
//  Nutrix
//
//  A compact macro dial: current value over the ring, "/target" beneath it,
//  a label, and a quiet "N g left" line. `ticked` swaps the solid track for
//  a dashed one (used for fats).
//

import SwiftUI

struct MacroRing: View {
	var label: String
	var current: Double
	var target: Double
	var unit: String = "g"
	var ticked: Bool = false

	private var progress: Double {
		guard target > 0 else { return 0 }
		return min(max(current / target, 0), 1)
	}

	private var remaining: Int { Int(max(target - current, 0).rounded()) }

	var body: some View {
		VStack(spacing: 8) {
			ZStack {
				track
				Circle()
					.trim(from: 0, to: progress)
					.stroke(Colors.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
					.rotationEffect(.degrees(-90))

				VStack(spacing: 0) {
					NxText("\(Int(current.rounded()))", variant: .h3)
					NxText("/\(Int(target.rounded()))", variant: .caption, color: .subtle)
				}
			}
			.frame(width: 76, height: 76)
			.animation(.easeOut(duration: 0.4), value: progress)

			NxText(label, variant: .bodySm, weight: .semibold)
			NxText("\(remaining) \(unit) left", variant: .caption, color: .muted)
		}
	}

	@ViewBuilder
	private var track: some View {
		if ticked {
			Circle()
				.stroke(
					Colors.grayLight,
					style: StrokeStyle(lineWidth: 6, lineCap: .butt, dash: [2, 4])
				)
		} else {
			Circle().stroke(Colors.grayLight, lineWidth: 6)
		}
	}
}

#Preview {
	HStack(spacing: 16) {
		MacroRing(label: "Protein", current: 104, target: 148)
		MacroRing(label: "Carbs", current: 168, target: 262)
		MacroRing(label: "Fats", current: 46, target: 71, ticked: true)
	}
	.padding(24)
}
