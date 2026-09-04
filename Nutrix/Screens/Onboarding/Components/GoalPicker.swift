//
//  GoalPicker.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/onboarding/goal-picker/.
//

import SwiftUI

private struct GoalOption {
    let key: PhysiqueGoalKind
    let label: String
    let description: String
    let icon: String // SF Symbol
}

private let goals: [GoalOption] = [
    .init(key: .loseWeight,       label: "Lose weight",        description: "A calorie deficit, paced and protein-led",  icon: "flame"),
    .init(key: .gainWeight,       label: "Build muscle",       description: "A small surplus, high-protein targets",     icon: "dumbbell"),
    .init(key: .maintainWeight,   label: "Maintain",           description: "Hold weight, dial in habits",               icon: "leaf"),
    .init(key: .improveEndurance, label: "Improve endurance",  description: "Carb-forward, recovery-aware",              icon: "waveform.path.ecg"),
]

struct GoalPicker: View {
    @Binding var value: PhysiqueGoalKind

    var body: some View {
        VStack(spacing: 12) {
            ForEach(goals, id: \.key) { goal in
                goalCard(goal)
            }
        }
    }

    private func goalCard(_ goal: GoalOption) -> some View {
        let selected = value == goal.key
        return Button { value = goal.key } label: {
            HStack(spacing: 12) {
                Image(systemName: goal.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(selected ? Colors.white : Colors.accent)
                    .frame(width: 48, height: 48)
                    .background(selected ? Colors.accent : Colors.background)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(goal.label)
                        .font(.manrope(.semibold, size: 15))
                        .foregroundStyle(Colors.text)
                    Text(goal.description)
                        .font(.manrope(.regular, size: 13))
                        .foregroundStyle(Colors.textMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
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
