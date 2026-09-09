//
//  FoodPicker.swift
//  Nutrix
//
//  Search the food database (or AI-estimate), dial in a serving + unit, and
//  hand back an IngredientDraft. Used by AddFoodView (tray) and DishEditorView.
//

import SwiftUI

struct FoodPicker: View {
	var onPick: (IngredientDraft) -> Void
	var onClose: () -> Void

	@State private var query = ""
	@State private var results: [FoodResult] = []
	@State private var isSearching = false
	@State private var isGenerating = false
	@State private var canGenerate = false
	@State private var hasSearched = false
	@State private var errorMessage: String?
	@State private var selected: FoodResult?

	private let nutritionService = NutritionService()

	var body: some View {
		Group {
			if let selected {
				ServingDetail(
					food: selected,
					onBack: { self.selected = nil },
					onPick: { draft in
						onPick(draft)
						self.selected = nil
						query = ""
						results = []
						hasSearched = false
					}
				)
			} else {
				searchList
			}
		}
	}

	private var searchList: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 20) {
				HStack(alignment: .top) {
					VStack(alignment: .leading, spacing: 2) {
						NxText("Add food", variant: .h2)
						NxText("Searching the food database", variant: .bodySm, color: .muted)
					}
					Spacer()
					closeButton
				}

				SearchField(text: $query, placeholder: "Search foods", onSubmit: runSearch)

				FlowChips(labels: NutritionMock.recentSearches) { label in
					query = label
					runSearch()
				}

				if isSearching {
					ProgressView().frame(maxWidth: .infinity).padding(.top, 24)
				} else if !results.isEmpty {
					HStack {
						NxText("\(results.count) result\(results.count == 1 ? "" : "s")", variant: .overline, color: .muted)
						Spacer()
						NxText("per 100 g", variant: .caption, color: .subtle)
					}
					VStack(spacing: 0) {
						ForEach(results) { food in
							if food.id != results.first?.id { Rectangle().fill(Colors.separator).frame(height: 1) }
							FoodSearchRow(
								name: food.name,
								source: sourceLabel(for: food),
								calories: Int(food.per100g.calories.rounded()),
								protein: Int(food.per100g.protein.rounded()),
								carbs: Int(food.per100g.carbohydrates.rounded()),
								fats: Int(food.per100g.fats.rounded()),
								onAdd: { selected = food }
							)
						}
					}
				} else if let errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				} else if hasSearched {
					NxText("No matches in the database.", variant: .bodySm, color: .muted)
				}

				if canGenerate && !isSearching {
					generatePrompt
				}
			}
			.padding(24)
		}
	}

	private var generatePrompt: some View {
		Card {
			VStack(alignment: .leading, spacing: 10) {
				NxText("Can't find it?", variant: .body, weight: .semibold)
				NxText("Estimate the nutrition for “\(query.trimmingCharacters(in: .whitespaces))” with AI.", variant: .caption, color: .muted)
				NxButton(variant: .outlined, label: "Estimate with AI", loading: isGenerating, fullWidth: true, action: runGenerate)
			}
		}
	}

	private var closeButton: some View {
		Button {
			onClose()
		} label: {
			Image(systemName: "xmark")
				.font(.system(size: 14, weight: .bold))
				.foregroundStyle(Colors.text)
				.frame(width: 32, height: 32)
				.background(Colors.backgroundAlt)
				.clipShape(Circle())
		}
		.buttonStyle(NxPressStyle())
	}

	private func sourceLabel(for food: FoodResult) -> String {
		let origin: String

		switch food.source {
		case "CUSTOM": origin = "Custom"
		case "LLM": origin = "AI estimate"
		default: origin = food.source
		}

		if food.source == "LLM", let confidence = food.confidence {
			return "\(origin) · \(Int((confidence * 100).rounded()))% confidence"
		}

		return "\(origin) · per 100 g"
	}

	private func runSearch() {
		let trimmed = query.trimmingCharacters(in: .whitespaces)
		guard !trimmed.isEmpty else { return }
		isSearching = true
		errorMessage = nil
		Task {
			do {
				let response = try await nutritionService.searchFood(trimmed)
				results = response.results
				canGenerate = response.canGenerate
			} catch {
				results = []
				canGenerate = false
				errorMessage = error.localizedDescription
			}
			hasSearched = true
			isSearching = false
		}
	}

	private func runGenerate() {
		let trimmed = query.trimmingCharacters(in: .whitespaces)
		guard !trimmed.isEmpty else { return }
		isGenerating = true
		errorMessage = nil
		Task {
			do {
				let food = try await nutritionService.generateFood(trimmed)
				results = [food] + results.filter { $0.id != food.id }
				canGenerate = false
			} catch {
				errorMessage = error.localizedDescription
			}
			isGenerating = false
		}
	}
}

// MARK: - Serving detail

private struct ServingDetail: View {
	var food: FoodResult
	var onBack: () -> Void
	var onPick: (IngredientDraft) -> Void

	@State private var amount: Double
	@State private var unit: IngredientUnit = .gram

	private let unitOptions: [IngredientUnit] = [
		.gram, .milliliter, .liter, .ounce, .tablespoon, .teaspoon, .cup, .piece, .pack,
	]

	init(food: FoodResult, onBack: @escaping () -> Void, onPick: @escaping (IngredientDraft) -> Void) {
		self.food = food
		self.onBack = onBack
		self.onPick = onPick
		_amount = State(initialValue: food.servings.first?.grams ?? 100)
	}

	private func gramsPer(_ unit: IngredientUnit) -> Double {
		switch unit {
		case .gram, .milliliter: return 1
		case .liter: return 1000
		case .ounce: return 28.35
		case .tablespoon: return 15
		case .teaspoon: return 5
		case .cup: return 240
		case .piece, .pack: return food.servings.first?.grams ?? 100
		}
	}

	private var grams: Double { amount * gramsPer(unit) }
	private var factor: Double { grams / 100 }
	private var scaledCalories: Double { food.per100g.calories * factor }
	private var scaledProtein: Double { food.per100g.protein * factor }
	private var scaledCarbs: Double { food.per100g.carbohydrates * factor }
	private var scaledFats: Double { food.per100g.fats * factor }

	private func selectUnit(_ next: IngredientUnit) {
		guard next != unit else { return }
		let currentGrams = grams
		unit = next
		let converted = currentGrams / gramsPer(next)
		amount = next == .gram ? converted.rounded() : (converted * 10).rounded() / 10
	}

	private var presets: [ServingPreset] {
		if !food.servings.isEmpty {
			return food.servings.map { ServingPreset(label: $0.label, grams: $0.grams) }
		}

		return []
	}

	var body: some View {
		VStack(spacing: 0) {
			ScrollView {
				VStack(alignment: .leading, spacing: 24) {
					HStack(alignment: .top) {
						VStack(alignment: .leading, spacing: 2) {
							NxText(food.name, variant: .h2)
							NxText("per 100 g · scale below", variant: .bodySm, color: .muted)
						}
						Spacer()
						Button(action: onBack) {
							Image(systemName: "chevron.left")
								.font(.system(size: 14, weight: .bold))
								.foregroundStyle(Colors.text)
								.frame(width: 32, height: 32)
								.background(Colors.backgroundAlt)
								.clipShape(Circle())
						}
						.buttonStyle(NxPressStyle())
					}

					if let assumptions = food.assumptions, !assumptions.isEmpty {
						NxText(assumptions, variant: .caption, color: .subtle)
					}

					VStack(alignment: .leading, spacing: 10) {
						NxText("Unit", variant: .overline, color: .muted)
						ScrollView(.horizontal, showsIndicators: false) {
							HStack(spacing: 8) {
								ForEach(unitOptions, id: \.self) { option in
									Chip(label: option.shortLabel, selected: unit == option, onSelect: { _ in selectUnit(option) })
								}
							}
						}
					}

					VStack(alignment: .leading, spacing: 10) {
						NxText("Serving", variant: .overline, color: .muted)
						ServingStepper(value: $amount, unitLabel: unit.shortLabel, presets: unit == .gram ? presets : [])
					}

					VStack(alignment: .leading, spacing: 10) {
						NxText("This serving", variant: .overline, color: .muted)
						Card {
							VStack(spacing: 0) {
								addsRow("Calories", "\(NutritionFormat.integer(scaledCalories)) kcal")
								Divider()
								addsRow("Protein", NutritionFormat.grams(scaledProtein))
								Divider()
								addsRow("Carbohydrates", NutritionFormat.grams(scaledCarbs))
								Divider()
								addsRow("Fats", NutritionFormat.grams(scaledFats))
							}
						}
					}
				}
				.padding(24)
			}

			VStack(spacing: 6) {
				NxButton(variant: .filled, label: "Add · \(NutritionFormat.integer(scaledCalories)) kcal", fullWidth: true) {
					onPick(
						IngredientDraft(
							name: food.name,
							calories: Int(scaledCalories.rounded()),
							protein: Int(scaledProtein.rounded()),
							carbohydrates: Int(scaledCarbs.rounded()),
							fats: Int(scaledFats.rounded()),
							quantity: amount,
							unit: unit,
							foodId: food.id
						)
					)
				}
			}
			.padding(.horizontal, 24)
			.padding(.top, 12)
			.padding(.bottom, 8)
			.background(Colors.background)
			.overlay(alignment: .top) { Rectangle().fill(Colors.separator).frame(height: 1) }
		}
	}

	private func addsRow(_ label: String, _ value: String) -> some View {
		HStack {
			NxText(label, variant: .body, weight: .semibold)
			Spacer()
			NxText(value, variant: .body, weight: .bold).frame(minWidth: 84, alignment: .trailing)
		}
		.padding(.vertical, 12)
	}
}

// MARK: - Chip flow

struct FlowChips: View {
	var labels: [String]
	var onTap: (String) -> Void

	var body: some View {
		ScrollView(.horizontal, showsIndicators: false) {
			HStack(spacing: 8) {
				ForEach(labels, id: \.self) { label in
					Chip(label: label, selected: false, onSelect: { _ in onTap(label) })
				}
			}
		}
	}
}
