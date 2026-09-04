//
//  NxButton.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/button.tsx.
//  Icons are SF Symbols (system names) in place of lucide glyphs.
//

import SwiftUI

enum NxButtonVariant {
    case filled, outlined, tinted, ghost, text
}

enum NxButtonSize {
    case sm, md, lg
    case iconSm, iconMd, iconLg

    var isIcon: Bool {
        switch self {
        case .iconSm, .iconMd, .iconLg: return true
        default: return false
        }
    }

    var paddingH: CGFloat {
        switch self {
        case .sm: return 18
        case .md: return 24
        case .lg: return 32
        default: return 0
        }
    }

    var paddingV: CGFloat {
        switch self {
        case .sm: return 10
        case .md: return 14
        case .lg: return 16
        default: return 0
        }
    }

    var fontSize: CGFloat {
        switch self {
        case .sm: return 13
        case .md: return 15
        case .lg: return 16
        default: return 15
        }
    }

    var iconSize: CGFloat {
        switch self {
        case .sm: return 16
        case .md: return 18
        case .lg: return 20
        case .iconSm: return 18
        case .iconMd: return 20
        case .iconLg: return 20
        }
    }

    var wh: CGFloat {
        switch self {
        case .iconSm: return 40
        case .iconMd: return 44
        case .iconLg: return 48
        default: return 0
        }
    }
}

struct NxButton: View {
    var variant: NxButtonVariant = .filled
    var size: NxButtonSize = .md
    var label: String?
    var startIcon: String?
    var endIcon: String?
    var loading: Bool = false
    var disabled: Bool = false
    var fullWidth: Bool = false
    var action: () -> Void = {}

    private var isDisabled: Bool { disabled || loading }

    private var backgroundColor: Color? {
        if isDisabled && variant == .filled { return Color(hex: "D4D4D4") }
        switch variant {
        case .filled: return Colors.text
        case .tinted: return Colors.backgroundAlt
        case .outlined, .ghost, .text: return nil
        }
    }

    private var foregroundColor: Color {
        if isDisabled && variant == .filled { return Colors.white }
        switch variant {
        case .filled: return Colors.white
        case .outlined, .tinted, .ghost, .text:
            return isDisabled ? Colors.grayMid : Colors.text
        }
    }

    private var borderColor: Color? {
        guard variant == .outlined else { return nil }
        return isDisabled ? Colors.grayLight : Colors.text
    }

    var body: some View {
        Button(action: action) {
            content
                .frame(maxWidth: fullWidth ? .infinity : nil)
                .modifier(SizeModifier(size: size))
                .background(backgroundColor)
                .clipShape(Capsule())
                .overlay {
                    if let borderColor {
                        Capsule().stroke(borderColor, lineWidth: 1.5)
                    }
                }
        }
        .buttonStyle(NxPressStyle())
        .disabled(isDisabled)
        .frame(maxWidth: fullWidth ? .infinity : nil)
    }

    @ViewBuilder
    private var content: some View {
        if loading {
            ProgressView()
                .tint(foregroundColor)
                .controlSize(.small)
        } else {
            HStack(spacing: 6) {
                if let startIcon {
                    Image(systemName: startIcon)
                        .font(.system(size: size.iconSize, weight: .semibold))
                }
                if let label, !size.isIcon {
                    Text(label)
                        .font(.manrope(.bold, size: size.fontSize))
                        .underline(variant == .text)
                }
                if let endIcon {
                    Image(systemName: endIcon)
                        .font(.system(size: size.iconSize, weight: .semibold))
                }
            }
            .foregroundStyle(foregroundColor)
        }
    }

    private struct SizeModifier: ViewModifier {
        let size: NxButtonSize

        func body(content: Content) -> some View {
            if size.isIcon {
                content.frame(width: size.wh, height: size.wh)
            } else if size == .md || size == .sm || size == .lg {
                content
                    .padding(.horizontal, size.paddingH)
                    .padding(.vertical, size.paddingV)
            } else {
                content
            }
        }
    }
}

/// Fast tactile press: scale 0.98 (matches the RN `--dur-tap` feel).
struct NxPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
