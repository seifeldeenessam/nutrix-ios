//
//  ActivityPicker.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/onboarding/activity-picker/.
//

import SwiftUI

private struct ActivityOption {
    let key: CustomerActivityLevel
    let label: String
    let description: String
    let icon: String // SF Symbol
    let barCount: Int
}

private let levels: [ActivityOption] = [
    .init(key: .sedentary,         label: "Sedentary",          description: "Little or no exercise",  icon: "moon",            barCount: 1),
    .init(key: .lightlyActive,     label: "Lightly Active",     description: "1–3 days/week",          icon: "figure.walk",     barCount: 2),
    .init(key: .moderatelyActive,  label: "Moderately Active",  description: "3–5 days/week",          icon: "figure.run",      barCount: 3),
    .init(key: .veryActive,        label: "Very Active",        description: "6–7 days/week",          icon: "bolt",            barCount: 5),
]

struct ActivityPicker: View {
    @Binding var value: CustomerActivityLevel

    var body: some View {
        VStack(spacing: 12) {
            ForEach(levels, id: \.key) { level in
                activityCard(level)
            }
        }
    }

    private func activityCard(_ level: ActivityOption) -> some View {
        let selected = value == level.key
        return Button { value = level.key } label: {
            HStack(spacing: 12) {
                Image(systemName: level.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(selected ? Colors.white : Colors.accent)
                    .frame(width: 48, height: 48)
                    .background(selected ? Colors.accent : Colors.background)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(level.label)
                        .font(.manrope(.semibold, size: 15))
                        .foregroundStyle(Colors.text)
                    Text(level.description)
                        .font(.manrope(.regular, size: 13))
                        .foregroundStyle(Colors.textMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                IntensityBars(count: level.barCount, selected: selected)
            }
            .padding(16)
            .background(Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(selected ? Colors.accent : Color.clear, lineWidth: 1)
            }
        }
        .buttonStyle(NxPressStyle())
    }
}

// MARK: - Intensity bars (5-bar visual, from intensity-bars.tsx)

private let totalBars = 5
private let maxBarHeight: CGFloat = 28

private struct IntensityBars: View {
    let count: Int
    let selected: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(0..<totalBars, id: \.self) { i in
                let isActive = i < count
                let height = CGFloat(i + 1) / CGFloat(totalBars) * maxBarHeight
                let color: Color = {
                    if isActive { return selected ? Colors.accent : Colors.surfaceDark }
                    return selected ? Colors.white.opacity(0.2) : Colors.grayLight
                }()
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(color)
                    .frame(width: 4, height: height)
            }
        }
    }
}
