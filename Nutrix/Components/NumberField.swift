//
//  NumberField.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/number-field.tsx.
//

import SwiftUI

struct NumberField: View {
    var label: String?
    var helperText: String?
    var min: Double?
    var max: Double?
    var step: Double = 1
    @Binding var value: Double
    var disabled: Bool = false

    @State private var text: String = ""

    private var iconColor: Color { disabled ? Colors.grayMid : Colors.text }

    private func clamp(_ n: Double) -> Double {
        var v = n
        if let min { v = Swift.max(min, v) }
        if let max { v = Swift.min(max, v) }
        return v
    }

    private func adjust(_ delta: Double) {
        let next = clamp((Double(text) ?? 0) + delta)
        value = next
        text = format(next)
    }

    private func format(_ n: Double) -> String {
        n == n.rounded() ? String(Int(n)) : String(n)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let label {
                NxText(label, variant: .caption, color: .muted, weight: .medium)
            }
            HStack {
                TextField("", text: $text)
                    .font(.manrope(.medium, size: 22))
                    .foregroundStyle(Colors.text)
                    .keyboardType(.decimalPad)
                    .disabled(disabled)
                    .onSubmit { commit() }

                HStack(spacing: 16) {
                    Button { adjust(-step) } label: {
                        Image(systemName: "minus").font(.system(size: 20)).foregroundStyle(iconColor)
                    }
                    Button { adjust(step) } label: {
                        Image(systemName: "plus").font(.system(size: 20)).foregroundStyle(iconColor)
                    }
                }
                .disabled(disabled)
            }
            .padding(.vertical, 4)

            Rectangle().fill(Colors.grayLight).frame(height: 1)

            if let helperText {
                NxText(helperText, variant: .caption, color: .muted)
            }
        }
        .onAppear { text = format(value) }
    }

    private func commit() {
        let parsed = Double(text) ?? (min ?? 0)
        let clamped = clamp(parsed)
        value = clamped
        text = format(clamped)
    }
}
