//
//  SearchField.swift
//  Nutrix
//
//  Filled pill search input with a leading magnifier and a trailing clear
//  button. Used where the underline NxTextField would read too quiet.
//

import SwiftUI

struct SearchField: View {
	@Binding var text: String
	var placeholder: String = "Search"
	var onSubmit: () -> Void = {}

	@FocusState private var focused: Bool

	var body: some View {
		HStack(spacing: 10) {
			Image(systemName: "magnifyingglass")
				.font(.system(size: 17, weight: .medium))
				.foregroundStyle(Colors.textMuted)

			TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Colors.textMuted))
				.font(.manrope(.medium, size: 16))
				.foregroundStyle(Colors.text)
				.tint(Colors.text)
				.focused($focused)
				.autocorrectionDisabled()
				.textInputAutocapitalization(.never)
				.submitLabel(.search)
				.onSubmit(onSubmit)

			if !text.isEmpty {
				Button {
					text = ""
				} label: {
					Image(systemName: "xmark")
						.font(.system(size: 13, weight: .bold))
						.foregroundStyle(Colors.textMuted)
				}
				.buttonStyle(NxPressStyle())
			}
		}
		.padding(.horizontal, 16)
		.padding(.vertical, 14)
		.background(Colors.backgroundAlt)
		.clipShape(Capsule())
	}
}

#Preview {
	SearchField(text: .constant("chicken breast"), placeholder: "Search foods")
		.padding(24)
}
