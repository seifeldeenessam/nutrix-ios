//
//  NxTextField.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/text-field.tsx: a large single-line
//  field with an underline rule that thickens/colors on focus or error.
//

import SwiftUI

enum FieldState {
    case `default`, error
}

struct NxTextField: View {
    @Binding var text: String
    var placeholder: String = ""
    var state: FieldState = .default
    var helperText: String?
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType?
    var autocapitalization: TextInputAutocapitalization = .never

    @FocusState private var focused: Bool

    private var ruleColor: Color {
        if state == .error { return Colors.error }
        return focused ? Colors.text : Colors.grayLight
    }

    private var ruleWidth: CGFloat {
        (state == .error || focused) ? 1.5 : 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Colors.textMuted))
                .font(.manrope(.medium, size: 22))
                .foregroundStyle(Colors.text)
                .tint(Colors.text)
                .focused($focused)
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .textInputAutocapitalization(autocapitalization)
                .autocorrectionDisabled()
                .padding(.vertical, 4)

            Rectangle()
                .fill(ruleColor)
                .frame(height: ruleWidth)

            if let helperText, !helperText.isEmpty {
                NxText(helperText, variant: .caption, color: state == .error ? .error : .muted)
            } else if state == .error {
                NxText("", variant: .caption, color: .error)
            }
        }
    }
}
