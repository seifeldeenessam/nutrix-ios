//
//  Ruler.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

private let tickPitch: CGFloat = 12   // centre-to-centre distance between ticks
private let rulerHeight: CGFloat = 80

struct Ruler: View {
	@Binding var value: Double
	var min: Double
	var max: Double
	var step: Double = 1
	var unit: String?
	var caption: String?

	@State private var offset: CGFloat = 0
	@State private var dragStartOffset: CGFloat = 0
	@State private var isDragging = false
	@State private var lastHapticIdx: Int = -1

	private let haptic = UIImpactFeedbackGenerator(style: .light)

	private var totalSteps: Int { Int(((max - min) / step).rounded()) }

	// Offset from the leading edge that places tick `idx` under the centre pointer.
	// Uses the actual container width so the HStack is positioned explicitly, not via
	// ZStack centering (which causes render skipping when the tape is very wide).
	private func offsetFor(idx: Double, width: CGFloat) -> CGFloat {
		width / 2 - 0.75 - CGFloat(idx) * tickPitch
	}

	private func idxFromOffset(_ off: CGFloat, width: CGFloat) -> Double {
		(width / 2 - 0.75 - off) / tickPitch
	}

	var body: some View {
		VStack(spacing: 16) {
			// Large readout
			HStack(alignment: .lastTextBaseline, spacing: 4) {
				Text(formatValue(value))
					.font(.manrope(.extrabold, size: 96))
					.foregroundStyle(Colors.text)
					.contentTransition(.numericText())
				if let unit {
					Text(unit)
						.font(.manrope(.regular, size: 20))
						.foregroundStyle(Colors.textTertiary)
				}
			}

			// Tick tape
			GeometryReader { geo in
				let width = geo.size.width

				// Clear fill establishes the full-width clipping frame.
				// The HStack is overlaid from the leading edge and shifted by `offset`,
				// which is computed from the real width so tick positions are exact.
				Color.clear
					.overlay(alignment: .topLeading) {
						HStack(alignment: .bottom, spacing: tickPitch - 1.5) {
							ForEach(0...totalSteps, id: \.self) { i in
								Rectangle()
									.fill(Colors.grayLight)
									.frame(width: 1.5, height: tickHeight(index: i))
									.frame(maxHeight: rulerHeight, alignment: .bottom)
							}
						}
						.offset(x: offset)
						.allowsHitTesting(false)
					}
					.clipped()
					// Centre pointer rendered outside the clip so it is always visible
					.overlay(alignment: .top) {
						Rectangle()
							.fill(Colors.text)
							.frame(width: 2, height: rulerHeight)
							.shadow(color: Colors.black.opacity(1), radius: 1)
							.allowsHitTesting(false)
					}
					.contentShape(Rectangle())
					.gesture(
						DragGesture(minimumDistance: 1)
							.onChanged { g in
								isDragging = true
								let minOff = width / 2 - 0.75 - CGFloat(totalSteps) * tickPitch
								let maxOff = width / 2 - 0.75
								let raw = dragStartOffset + g.translation.width
								offset = Swift.max(minOff, Swift.min(maxOff, raw))
								let idx = Swift.max(0, Swift.min(Double(totalSteps), idxFromOffset(offset, width: width).rounded()))
								let intIdx = Int(idx)
								if intIdx != lastHapticIdx {
									haptic.impactOccurred()
									lastHapticIdx = intIdx
								}
								let rawVal = min + idx * step
								value = Double(String(format: step < 1 ? "%.1f" : "%.0f", rawVal)) ?? rawVal
							}
							.onEnded { g in
								let minOff = width / 2 - 0.75 - CGFloat(totalSteps) * tickPitch
								let maxOff = width / 2 - 0.75
								let raw = dragStartOffset + g.translation.width
								let clamped = Swift.max(minOff, Swift.min(maxOff, raw))
								let snappedIdx = Swift.max(0, Swift.min(Double(totalSteps), idxFromOffset(clamped, width: width).rounded()))
								let snappedOff = offsetFor(idx: snappedIdx, width: width)
								withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
									offset = snappedOff
								}
								dragStartOffset = snappedOff
								let rawVal = min + snappedIdx * step
								value = Double(String(format: step < 1 ? "%.1f" : "%.0f", rawVal)) ?? rawVal
								isDragging = false
							}
					)
					.onAppear {
						let idx = ((value - min) / step).rounded()
						offset = offsetFor(idx: idx, width: width)
						dragStartOffset = offset
					}
					.onChange(of: value) { _, newValue in
						guard !isDragging else { return }
						let idx = ((newValue - min) / step).rounded()
						let newOff = offsetFor(idx: idx, width: width)
						guard abs(newOff - offset) > 0.5 else { return }
						withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
							offset = newOff
						}
						dragStartOffset = newOff
					}
			}
			.frame(height: rulerHeight)

			if let caption {
				NxText(caption, variant: .caption, color: .muted)
			}
		}
		.frame(maxWidth: .infinity)
	}

	private func tickHeight(index: Int) -> CGFloat {
		let stepsPerMinor = Int((1.0 / step).rounded())
		let stepsPerMajor = stepsPerMinor * 10
		let stepsPerHalf = stepsPerMinor * 5
		if stepsPerMajor > 0 && index % stepsPerMajor == 0 { return 42 }
		if stepsPerHalf > 0 && index % stepsPerHalf == 0 { return 26 }
		return 16
	}

	private func formatValue(_ v: Double) -> String {
		step < 1 ? String(format: "%.1f", v) : String(Int(v.rounded()))
	}
}
