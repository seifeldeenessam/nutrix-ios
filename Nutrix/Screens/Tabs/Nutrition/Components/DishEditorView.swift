//
//  DishEditorView.swift
//  Nutrix
//
//  Create or edit a saved dish: name it, add foods, tweak servings.
//

import SwiftUI

struct DishEditorView: View {
	var existing: DishTemplate?
	var onDone: () -> Void

	@Environment(\.dismiss) private var dismiss
	@State private var name: String
	@State private var drafts: [IngredientDraft]
	@State private var showPicker = false
	@State private var isSaving = false
	@State private var errorMessage: String?

	init(existing: DishTemplate? = nil, onDone: @escaping () -> Void) {
		self.existing = existing
		self.onDone = onDone
		_name = State(initialValue: existing?.name ?? "")
		_drafts = State(
			initialValue: (existing?.ingredients ?? []).map { i in
				IngredientDraft(
					name: i.name,
					calories: i.calories,
					protein: i.protein,
					carbohydrates: i.carbohydrates,
					fats: i.fats,
					quantity: i.quantity,
					unit: i.unit,
					foodId: i.foodId
				)
			}
		)
	}

	private var totalCalories: Int { drafts.reduce(0) { $0 + $1.calories } }
	private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && !drafts.isEmpty && drafts.count <= 20 }

	var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				ScrollView {
					VStack(alignment: .leading, spacing: 20) {
						VStack(alignment: .leading, spacing: 8) {
							NxText("Name", variant: .overline, color: .muted)
							NxTextField(text: $name, placeholder: "e.g. Greek yogurt bowl")
						}

						HStack {
							NxText("Ingredients", variant: .overline, color: .muted)
							Spacer()
							NxText("\(totalCalories) kcal", variant: .caption, color: .muted)
						}

						if drafts.isEmpty {
							NxText("No ingredients yet. Add a food to get started.", variant: .bodySm, color: .muted)
						} else {
							VStack(spacing: 0) {
								ForEach(drafts) { d in
									HStack {
										VStack(alignment: .leading, spacing: 2) {
											NxText(d.name, variant: .body, weight: .semibold)
											NxText("\(NutritionFormat.integer(d.quantity)) \(d.unit.shortLabel) · \(d.calories) kcal", variant: .caption, color: .muted)
										}
										Spacer()
										Button {
											drafts.removeAll { $0.id == d.id }
										} label: {
											Image(systemName: "minus.circle.fill").foregroundStyle(Colors.textMuted)
										}
									}
									.padding(.vertical, 10)
									if d.id != drafts.last?.id { Rectangle().fill(Colors.separator).frame(height: 1) }
								}
							}
						}

						NxButton(variant: .outlined, label: "Add food", startIcon: "plus", fullWidth: true) {
							showPicker = true
						}

						if let errorMessage {
							NxText(errorMessage, variant: .bodySm, color: .error)
						}
					}
					.padding(24)
				}

				NxButton(variant: .filled, label: existing == nil ? "Save dish" : "Save changes", loading: isSaving, fullWidth: true) {
					Task { await save() }
				}
				.disabled(!canSave)
				.padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 8)
				.background(Colors.background)
				.overlay(alignment: .top) { Rectangle().fill(Colors.separator).frame(height: 1) }
			}
			.background(Colors.background.ignoresSafeArea())
			.navigationTitle(existing == nil ? "New dish" : "Edit dish")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
			}
			.sheet(isPresented: $showPicker) {
				NavigationStack {
					FoodPicker(
						onPick: { draft in
							drafts.append(draft)
							showPicker = false
						},
						onClose: { showPicker = false }
					)
					.background(Colors.background.ignoresSafeArea())
					.toolbar(.hidden, for: .navigationBar)
				}
			}
		}
	}

	private func save() async {
		isSaving = true
		errorMessage = nil
		let payload = drafts.map(\.asPayload)
		let trimmed = name.trimmingCharacters(in: .whitespaces)
		let result: DishTemplate?
		if let existing {
			result = await DishStore.shared.update(id: existing.id, name: trimmed, ingredients: payload)
		} else {
			result = await DishStore.shared.save(name: trimmed, ingredients: payload)
		}
		isSaving = false
		if result == nil {
			errorMessage = DishStore.shared.errorMessage
		} else {
			onDone()
			dismiss()
		}
	}
}
