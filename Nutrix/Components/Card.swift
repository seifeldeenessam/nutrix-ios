//
//  Card.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/card.tsx.
//

import SwiftUI

enum CardMode {
    case elevated, tinted
}

struct Card<Content: View>: View {
    var mode: CardMode = .tinted
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(20)
            .background(mode == .elevated ? Colors.white : Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(
                color: mode == .elevated ? Color(hex: "0A0A0A").opacity(0.06) : .clear,
                radius: 8, x: 0, y: 2
            )
    }
}
