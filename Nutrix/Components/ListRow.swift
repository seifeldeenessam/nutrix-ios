//
//  ListRow.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/list-row.tsx. Icons are SF Symbols.
//

import SwiftUI

struct ListRow: View {
    var icon: String?
    var title: String
    var subtitle: String?
    var trailingIcon: String? = "chevron.right"
    var hideDivider: Bool = false
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 16) {
                    if let icon {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Colors.text)
                            .frame(width: 36, height: 36)
                            .background(Colors.backgroundAlt)
                            .clipShape(Circle())
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.manrope(.semibold, size: 15))
                            .foregroundStyle(Colors.text)
                        if let subtitle {
                            NxText(subtitle, variant: .bodySm, color: .muted)
                        }
                    }
                    Spacer()
                    if let trailingIcon {
                        Image(systemName: trailingIcon)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Colors.textMuted)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 16)
                .frame(minHeight: 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(NxPressStyle())

            if !hideDivider {
                Rectangle().fill(Colors.grayLight).frame(height: 1)
            }
        }
    }
}
