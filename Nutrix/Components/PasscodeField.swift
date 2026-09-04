//
//  PasscodeField.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/passcode-field.tsx: N single-character
//  cells backed by a hidden numeric field, with a group gap after index 3.
//

import SwiftUI

struct PasscodeField: View {
    var length: Int = 6
    @Binding var value: String
    var helperText: String?
    var error: String?
    var onComplete: (String) -> Void = { _ in }

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                HStack(spacing: 8) {
                    ForEach(0..<length, id: \.self) { i in
                        cell(index: i)
                            .padding(.leading, i == 3 ? 8 : 0)
                    }
                }

                // Hidden capture field.
                TextField("", text: binding)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($focused)
                    .frame(width: 1, height: 1)
                    .opacity(0.01)
            }
            .contentShape(Rectangle())
            .onTapGesture { focused = true }

            if let error {
                NxText(error, variant: .caption, color: .error)
            } else if let helperText {
                NxText(helperText, variant: .caption, color: .muted)
            }
        }
        .onAppear { focused = true }
    }

    private var binding: Binding<String> {
        Binding(
            get: { value },
            set: { newValue in
                let cleaned = String(newValue.filter(\.isNumber).prefix(length))
                value = cleaned
                if cleaned.count == length { onComplete(cleaned) }
            }
        )
    }

    private func cell(index: Int) -> some View {
        let digit = index < value.count
            ? String(value[value.index(value.startIndex, offsetBy: index)])
            : ""
        let isCurrent = focused && value.count == index
        let isLastFilled = focused && value.count == length && index == length - 1
        let active = isCurrent || isLastFilled

        return RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Colors.surface)
            .frame(height: 64)
            .frame(maxWidth: .infinity)
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(active ? Colors.text : Colors.grayLight, lineWidth: 1.5)
            }
            .overlay {
                Text(digit)
                    .font(.manrope(.bold, size: 22))
                    .foregroundStyle(Colors.text)
            }
    }
}
