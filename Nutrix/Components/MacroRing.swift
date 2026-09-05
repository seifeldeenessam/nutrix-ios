//
//  MacroRing.swift
//  Nutrix
//

import SwiftUI

struct MacroRing: View {
	var label: String
	var current: Double
	var target: Double
	var color: Color

	private var progress: Double {
		guard target > 0 else { return 0 }
		return min(current / target, 1)
	}

	var body: some View {
		VStack(spacing: 8) {
			ZStack {
				Circle().stroke(Colors.grayLight, lineWidth: 8)
				Circle()
					.trim(from: 0, to: progress)
					.stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
					.rotationEffect(.degrees(-90))
				NxText("\(Int(current))", variant: .h3)
			}
			.frame(width: 72, height: 72)
			NxText(label, variant: .caption, color: .muted)
		}
	}
}
