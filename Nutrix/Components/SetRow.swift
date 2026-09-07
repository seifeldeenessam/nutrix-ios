//
//  SetRow.swift
//  Nutrix
//
//  One logged set inside an exercise card: order, reps, weight, and the
//  set's volume, with an optional record marker.
//

import SwiftUI

struct SetRow: View {
	var index: Int
	var reps: Int
	var weightText: String
	var volume: Int
	var isPR: Bool = false

	var body: some View {
		HStack(spacing: 12) {
			NxText(String(format: "%02d", index), variant: .bodySm, color: .subtle)
				.frame(width: 22, alignment: .leading)

			pair(value: "\(reps)", unit: "reps")
				.frame(width: 96, alignment: .leading)

			pair(value: weightText, unit: nil)

			if isPR { PRBadge() }

			Spacer(minLength: 8)

			NxText("\(volume)", variant: .bodySm, color: .subtle)
		}
		.padding(.vertical, 10)
	}

	@ViewBuilder
	private func pair(value: String, unit: String?) -> some View {
		HStack(alignment: .firstTextBaseline, spacing: 4) {
			NxText(value, variant: .body, weight: .bold)
			if let unit {
				NxText(unit, variant: .bodySm, color: .muted)
			}
		}
	}
}

#Preview {
	VStack(spacing: 0) {
		SetRow(index: 1, reps: 12, weightText: "60 kg", volume: 720)
		SetRow(index: 2, reps: 10, weightText: "75 kg", volume: 750)
		SetRow(index: 3, reps: 8, weightText: "82.5 kg", volume: 660, isPR: true)
	}
	.padding(24)
}
