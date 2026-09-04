//
//  BMIRange.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/onboarding/bmi-range/.
//  Displays a segmented color bar for BMI 15–40 with a triangle indicator and
//  a category label.
//

import SwiftUI

private struct BMISegment {
    let label: String
    let color: Color
    let start: Double
    let end: Double
}

private let bmiMin: Double = 15
private let bmiMax: Double = 40
private let bmiRange: Double = bmiMax - bmiMin

private let segments: [BMISegment] = [
    .init(label: "Underweight", color: Color(hex: "79B6FF"), start: 15, end: 18.5),
    .init(label: "Healthy",     color: Color(hex: "9BE89B"), start: 18.5, end: 25),
    .init(label: "Overweight",  color: Color(hex: "FEE540"), start: 25, end: 30),
    .init(label: "Obese",       color: Color(hex: "FF8585"), start: 30, end: 40),
]

private func category(for bmi: Double) -> BMISegment {
    segments.first { bmi < $0.end } ?? segments.last!
}

struct BMIRange: View {
    var bmi: Double

    var body: some View {
        Card(mode: .tinted) {
            VStack(spacing: 12) {
                HStack {
                    Text("BMI \(String(format: "%.1f", bmi))")
                        .font(.manrope(.regular, size: 14))
                        .foregroundStyle(Colors.textTertiary)
                    Spacer()
                    Text(category(for: bmi).label)
                        .font(.manrope(.semibold, size: 14))
                        .foregroundStyle(category(for: bmi).color)
                }

                GeometryReader { geo in
                    let barWidth = geo.size.width
                    let indicatorX = min(max(((bmi - bmiMin) / bmiRange) * barWidth, 0), barWidth)

                    ZStack(alignment: .top) {
                        // Triangle indicator
                        Triangle()
                            .fill(Colors.text)
                            .frame(width: 10, height: 8)
                            .offset(x: indicatorX - barWidth / 2)

                        // Segmented bar (below indicator)
                        HStack(spacing: 0) {
                            ForEach(Array(segments.enumerated()), id: \.offset) { i, seg in
                                let widthPct = (seg.end - seg.start) / bmiRange
                                Rectangle()
                                    .fill(seg.color)
                                    .frame(width: barWidth * widthPct, height: 8)
                                    .clipShape(
                                        .rect(
                                            topLeadingRadius: i == 0 ? 4 : 0,
                                            bottomLeadingRadius: i == 0 ? 4 : 0,
                                            bottomTrailingRadius: i == segments.count - 1 ? 4 : 0,
                                            topTrailingRadius: i == segments.count - 1 ? 4 : 0
                                        )
                                    )
                            }
                        }
                        .padding(.top, 12)
                    }
                }
                .frame(height: 8 + 12) // bar + indicator height
            }
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.closeSubpath()
        }
    }
}
