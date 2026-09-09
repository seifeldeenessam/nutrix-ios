//
//  LogDishSheet.swift
//  Nutrix
//
//  Pick a meal and a whole-dish multiplier, then log a saved dish into today.
//

import SwiftUI

struct LogDishSheet: View {
	var template: DishTemplate
	var onDone: () -> Void

	@Environment(\.dismiss) private var dismiss
	@State private var meal = MealSlot.suggested()
	@State private var multiplier = 1.0
	@State private var isWorking = false
	@State private var errorMessage: String?

	private let meals = ["Breakfast", "Lunch", "Dinner", "Snack"]
	private let multiplierOptions = [
		SegmentedOption(label: "×0.5", value: "0.5"),
		SegmentedOption(label: "×1", value: "1"),
		SegmentedOption(label: "×2", value: "2"),
	]
	private var multiplierValue: Binding<String> {
		Binding(
			get: { multiplier == 0.5 ? "0.5" : multiplier == 2 ? "2" : "1" },
			set: { multiplier = Double($0) ?? 1 }
		)
	}

	private var scaled: MacroTotals {
		let m = template.macros
		return MacroTotals(
			calories: m.calories * multiplier,
			protein: m.protein * multiplier,
			carbs: m.carbs * multiplier,
			fats: m.fats * multiplier
		)
	}

	var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				ScrollView {
					VStack(alignment: .leading, spacing: 24) {
						VStack(alignment: .leading, spacing: 2) {
							NxText(template.name, variant: .h2)
							NxText("\(template.ingredients.count) ingredient\(template.ingredients.count == 1 ? "" : "s")", variant: .bodySm, color: .muted)
						}

						VStack(alignment: .leading, spacing: 10) {
							NxText("Meal", variant: .overline, color: .muted)
							HStack(spacing: 8) {
								ForEach(meals, id: \.self) { option in
									Chip(label: option, selected: meal == option, onSelect: { _ in meal = option })
								}
							}
						}

						VStack(alignment: .leading, spacing: 10) {
							NxText("Amount", variant: .overline, color: .muted)
							Segmented(options: multiplierOptions, value: multiplierValue)
						}

						VStack(alignment: .leading, spacing: 10) {
							NxText("This adds", variant: .overline, color: .muted)
							Card {
								VStack(spacing: 0) {
									row("Calories", "\(NutritionFormat.integer(scaled.calories)) kcal")
									Divider()
									row("Protein", NutritionFormat.grams(scaled.protein))
									Divider()
									row("Carbohydrates", NutritionFormat.grams(scaled.carbs))
									Divider()
									row("Fats", NutritionFormat.grams(scaled.fats))
								}
							}
						}

						if let errorMessage {
							NxText(errorMessage, variant: .bodySm, color: .error)
						}
					}
					.padding(24)
				}

				NxButton(variant: .filled, label: "Add to \(meal) · \(NutritionFormat.integer(scaled.calories)) kcal", loading: isWorking, fullWidth: true) {
					Task { await log() }
				}
				.padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 8)
				.background(Colors.background)
				.overlay(alignment: .top) { Rectangle().fill(Colors.separator).frame(height: 1) }
			}
			.background(Colors.background.ignoresSafeArea())
			.toolbar {
				ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
			}
			.navigationTitle("Log dish")
			.navigationBarTitleDisplayMode(.inline)
		}
	}

	private func row(_ label: String, _ value: String) -> some View {
		HStack {
			NxText(label, variant: .body, weight: .semibold)
			Spacer()
			NxText(value, variant: .body, weight: .bold)
		}
		.padding(.vertical, 12)
	}

	private func log() async {
		isWorking = true
		errorMessage = nil
		let ok = await DishStore.shared.logToToday(template: template, mealName: meal, multiplier: multiplier)
		isWorking = false
		if ok {
			onDone()
			dismiss()
		} else {
			errorMessage = DishStore.shared.errorMessage
		}
	}
}
