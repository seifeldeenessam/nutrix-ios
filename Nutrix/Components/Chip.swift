//
//  Chip.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/chip.tsx.
//

import SwiftUI

struct Chip: View {
    var label: String
    var selected: Bool = false
    var onSelect: (Bool) -> Void = { _ in }

    var body: some View {
        Button {
            onSelect(!selected)
        } label: {
            Text(label)
                .font(.manrope(.medium, size: 14))
                .foregroundStyle(selected ? Colors.white : Colors.text)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(selected ? Colors.text : .clear)
                .clipShape(Capsule())
                .overlay {
                    if !selected {
                        Capsule().stroke(Colors.grayLight, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(NxPressStyle())
    }
}
