//
//  Segmented.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/segmented.tsx.
//

import SwiftUI

struct SegmentedOption: Identifiable {
    var label: String
    var value: String
    var id: String { value }
}

struct Segmented: View {
    var options: [SegmentedOption]
    @Binding var value: String

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width
            let segmentWidth = options.isEmpty ? 0 : (trackWidth - 8) / CGFloat(options.count)
            let activeIndex = max(0, options.firstIndex { $0.value == value } ?? 0)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Colors.white)
                    .frame(width: segmentWidth, height: 32)
                    .shadow(color: Color(hex: "0A0A0A").opacity(0.04), radius: 2, x: 0, y: 1)
                    .offset(x: CGFloat(activeIndex) * segmentWidth)
                    .animation(.easeOut(duration: 0.2), value: value)
                    .padding(4)

                HStack(spacing: 0) {
                    ForEach(options) { opt in
                        Text(opt.label)
                            .font(.manrope(.semibold, size: 14))
                            .foregroundStyle(opt.value == value ? Colors.text : Colors.textTertiary)
                            .frame(width: segmentWidth)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                            .onTapGesture { value = opt.value }
                    }
                }
                .padding(4)
            }
        }
        .frame(height: 40)
        .background(Colors.backgroundAlt)
        .clipShape(Capsule())
    }
}
