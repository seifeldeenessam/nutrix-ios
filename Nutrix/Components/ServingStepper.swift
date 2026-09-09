//
//  ServingStepper.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct ServingPreset: Identifiable {
	var label: String
	var grams: Double
	var id: String { label }
}

struct ServingStepper: View {
	@Binding var value: Double
	/// Suffix shown after the number ("g", "ml", "tbsp"…).
	var unitLabel: String = "g"
	var step: Double = 1
	var presets: [ServingPreset] = []

	/// Free-text buffer while the value is being typed.
	@State private var draft = ""
	/// Whether the value box is showing the editable field vs the static number.
	@State private var isEditing = false
	@FocusState private var fieldFocused: Bool

	var body: some View {
		VStack(spacing: 16) {
			HStack(spacing: 16) {
				stepButton("minus") {
					commitDraft()
					value = max(step, value - step)
				}

				valueField
					.frame(maxWidth: .infinity)
					.padding(.vertical, 18)
					.background(Colors.backgroundAlt)
					.clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
					.contentShape(Rectangle())
					.onTapGesture { beginEditing() }

				stepButton("plus") {
					commitDraft()
					value += step
				}
			}

			if !presets.isEmpty {
				ScrollView(.horizontal, showsIndicators: false) {
					HStack(spacing: 8) {
						ForEach(presets) { preset in
							Chip(
								label: preset.label,
								selected: Int(value.rounded()) == Int(preset.grams.rounded()),
								onSelect: { _ in
									commitDraft()
									value = preset.grams
								}
							)
						}
					}
				}
			}
		}
		.onChange(of: fieldFocused) { _, focused in
			if !focused { commitDraft() }
		}
	}

	private var displayValue: String {
		value == value.rounded() ? String(Int(value)) : String(format: "%.1f", value)
	}

	private var valueField: some View {
		HStack(alignment: .firstTextBaseline, spacing: 4) {
			ZStack {
				// Always present so `.focused` stays registered; swapped by opacity.
				TextField("", text: $draft)
					.font(.manrope(.extrabold, size: 32))
					.foregroundStyle(Colors.text)
					.tint(Colors.text)
					.keyboardType(.decimalPad)
					.multilineTextAlignment(.center)
					.fixedSize()
					.focused($fieldFocused)
					.opacity(isEditing ? 1 : 0)
					.allowsHitTesting(isEditing)
					.onChange(of: draft) { _, raw in
						draft = sanitize(raw)
					}

				if !isEditing {
					NxText(displayValue, variant: .h1)
				}
			}
			NxText(unitLabel, variant: .body, color: .muted)
		}
		.toolbar {
			if isEditing {
				ToolbarItemGroup(placement: .keyboard) {
					Spacer()
					Button("Done") { fieldFocused = false }
				}
			}
		}
	}

	/// Digits plus a single decimal separator, capped at 6 chars.
	private func sanitize(_ raw: String) -> String {
		var seenDot = false
		var out = ""
		for char in raw {
			if char.isNumber {
				out.append(char)
			} else if char == "." || char == ",", !seenDot {
				seenDot = true
				out.append(".")
			}
			if out.count >= 6 { break }
		}
		return out
	}

	private func beginEditing() {
		guard !isEditing else { return }
		draft = displayValue
		isEditing = true
		fieldFocused = true
	}

	/// Fold the typed buffer back into `value`, clamped to at least one step,
	/// and drop back to the static display.
	private func commitDraft() {
		defer {
			draft = ""
			isEditing = false
		}
		guard isEditing else { return }
		if let parsed = Double(draft), parsed >= step {
			value = parsed
		} else {
			value = max(step, value)
		}
	}

	private func stepButton(_ icon: String, action: @escaping () -> Void) -> some View {
		Button(action: action) {
			Image(systemName: icon)
				.font(.system(size: 18, weight: .bold))
				.foregroundStyle(Colors.text)
				.frame(width: 48, height: 48)
				.overlay(Circle().stroke(Colors.grayLight, lineWidth: 1))
		}
		.buttonStyle(NxPressStyle())
	}
}

#Preview {
	ServingStepper(
		value: .constant(172),
		presets: [
			ServingPreset(label: "100 g", grams: 100),
			ServingPreset(label: "1 breast (172 g)", grams: 172),
			ServingPreset(label: "1 oz", grams: 28),
			ServingPreset(label: "1 cup diced", grams: 140),
		]
	)
	.padding(24)
}
