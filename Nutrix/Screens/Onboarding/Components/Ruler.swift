//
//  Ruler.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/onboarding/ruler/. Horizontal snap tape
//  with a centered accent pointer. Uses ScrollView + snapToInterval via
//  UIScrollView.decelerationRate.fast equivalent.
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
    @State private var scrollProxy: ScrollViewProxy? = nil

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
                        .scrollPosition(id: scrollIDBinding, anchor: .center)
                        .frame(height: rulerHeight)
                        .onAppear {
                            let idx = Int(((value - min) / step).rounded())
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

    // Bind scroll position index ↔ value
    private var scrollIDBinding: Binding<Int?> {
        Binding(
            get: { Int(((value - min) / step).rounded()) },
            set: { idx in
                guard let idx else { return }
                let raw = min + Double(idx) * step
                let clamped = Swift.max(min, Swift.min(max, raw))
                let rounded = (clamped / step).rounded() * step
                value = Double(String(format: step < 1 ? "%.1f" : "%.0f", rounded)) ?? rounded
            }
        )
    }

    private func tickHeight(index: Int) -> CGFloat {
        let stepsPerMinor = Int((1.0 / step).rounded())
        let stepsPerMajor = stepsPerMinor * 10
        let stepsPerHalf  = stepsPerMinor * 5
        if stepsPerMajor > 0 && index % stepsPerMajor == 0 { return 42 }
        if stepsPerHalf  > 0 && index % stepsPerHalf  == 0 { return 26 }
        return 16
    }

    private func formatValue(_ v: Double) -> String {
        step < 1 ? String(format: "%.1f", v) : String(Int(v.rounded()))
    }
}
