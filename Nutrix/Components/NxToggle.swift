//
//  Toggle.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/toggle.tsx.
//

import SwiftUI

struct NxToggle: View {
    @Binding var checked: Bool
    var disabled: Bool = false

    private let trackW: CGFloat = 52
    private let trackH: CGFloat = 32
    private let thumb: CGFloat = 26
    private let inset: CGFloat = 3

    private var travel: CGFloat { trackW - thumb - inset * 2 }

    var body: some View {
        Capsule()
            .fill(checked ? Colors.text : Colors.grayLight)
            .frame(width: trackW, height: trackH)
            .overlay(alignment: .leading) {
                Circle()
                    .fill(Colors.white)
                    .frame(width: thumb, height: thumb)
                    .shadow(color: Color(hex: "0A0A0A").opacity(0.04), radius: 2, x: 0, y: 1)
                    .padding(.leading, inset)
                    .offset(x: checked ? travel : 0)
            }
            .opacity(disabled ? 0.4 : 1)
            .animation(.easeOut(duration: 0.2), value: checked)
            .onTapGesture {
                if !disabled { checked.toggle() }
            }
    }
}
