//
//  Ruler.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

private let tickSpacing: CGFloat = 12
private let rulerHeight: CGFloat = 80

struct Ruler: View {
	@Binding var value: Double
	var min: Double
	var max: Double
	var step: Double = 1
	var unit: String?
	var caption: String?

	@State private var containerWidth: CGFloat = 0
	@State private var scrollIndex: Int? = nil

	private var totalSteps: Int { Int(((max - min) / step).rounded()) }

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
				ZStack(alignment: .top) {
					// Accent centre pointer
					Rectangle()
						.fill(Colors.text)
						.frame(width: 2, height: rulerHeight)
						.shadow(color: Colors.black.opacity(1), radius: 1)
						.frame(maxWidth: .infinity)
						.allowsHitTesting(false)
						.zIndex(1)

					ScrollViewReader { proxy in
						ScrollView(.horizontal, showsIndicators: false) {
							HStack(alignment: .bottom, spacing: tickSpacing - 1) {
								ForEach(0...totalSteps, id: \.self) { i in
									let h = tickHeight(index: i)
									Rectangle()
										.fill(Colors.grayLight)
										.frame(width: 1.5, height: h)
										.frame(maxHeight: rulerHeight, alignment: .bottom)
										.id(i)
								}
							}
							.padding(.horizontal, width / 2 - tickSpacing / 2)
							.scrollTargetLayout()
						}
						.scrollTargetBehavior(.viewAligned(limitBehavior: .always))
						.scrollPosition(id: $scrollIndex, anchor: .center)
						// Scroll → value: update value when the user drags to a new tick
						.onChange(of: scrollIndex) { _, newIdx in
							guard let newIdx else { return }
							let raw = min + Double(newIdx) * step
							let clamped = Swift.max(min, Swift.min(max, raw))
							let rounded = (clamped / step).rounded() * step
							let newValue = Double(String(format: step < 1 ? "%.1f" : "%.0f", rounded)) ?? rounded
							guard newValue != value else { return }
							value = newValue
						}
						// Value → scroll: animate to new position when value is set externally
						.onChange(of: value) { _, newValue in
							let newIdx = Int(((newValue - min) / step).rounded())
							guard scrollIndex != newIdx else { return }
							withAnimation { scrollIndex = newIdx }
						}
						.frame(height: rulerHeight)
						.onAppear {
							let idx = Int(((value - min) / step).rounded())
							scrollIndex = idx
							proxy.scrollTo(idx, anchor: .center)
						}
					}
				}
				.onAppear { containerWidth = width }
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
