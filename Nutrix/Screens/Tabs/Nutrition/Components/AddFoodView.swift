//
//  AddFoodView.swift
//  Nutrix
//
//  Two-step bottom sheet: search the food database, then dial in a serving and
//  log it into a meal.
//

import SwiftUI

struct AddFoodView: View {
	var diaryId: String?
	var initialMeal: String = "Snack"

	@Environment(\.dismiss) private var dismiss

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
		NavigationStack {
			Group {
				if let selected {
					ServingDetail(
						food: selected,
						initialMeal: initialMeal,
						diaryId: diaryId,
						onBack: { self.selected = nil },
						onLogged: { dismiss() }
					)
				} else {
					searchList
				}
			}
			.background(Colors.background.ignoresSafeArea())
			.toolbar(.hidden, for: .navigationBar)
		}
	}

	// MARK: Search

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
				NxButton(
					variant: .outlined,
					label: "Estimate with AI",
					loading: isGenerating,
					fullWidth: true,
					action: runGenerate
				)
			}
		}
	}

	private var closeButton: some View {
		Button { dismiss() } label: {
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
			case "USDA": origin = "USDA"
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
	var initialMeal: String
	var diaryId: String?
	var onBack: () -> Void
	var onLogged: () -> Void

	@State private var meal: String
	@State private var grams: Double
	@State private var isSaving = false
	@State private var errorMessage: String?

	private let diaryService = NutritionDiaryService()
	private let meals = ["Breakfast", "Lunch", "Dinner", "Snack"]

	init(food: FoodResult, initialMeal: String, diaryId: String?, onBack: @escaping () -> Void, onLogged: @escaping () -> Void) {
		self.food = food
		self.initialMeal = initialMeal
		self.diaryId = diaryId
		self.onBack = onBack
		self.onLogged = onLogged
		_meal = State(initialValue: initialMeal)
		_grams = State(initialValue: food.servings.first?.grams ?? 100)
	}

	private var factor: Double { grams / 100 }
	private var scaledCalories: Double { food.per100g.calories * factor }
	private var scaledProtein: Double { food.per100g.protein * factor }
	private var scaledCarbs: Double { food.per100g.carbohydrates * factor }
	private var scaledFats: Double { food.per100g.fats * factor }

	private var goal: NutritionGoal? { NutritionStore.shared.goal }

	private var subtitle: String {
		switch food.source {
			case "USDA": return "USDA · database entry"
			case "CUSTOM": return "Your custom food"
			case "LLM": return "AI estimate · per 100 g"
			default: return "Database entry"
		}
	}

	var body: some View {
		VStack(spacing: 0) {
			ScrollView {
				VStack(alignment: .leading, spacing: 24) {
					HStack(alignment: .top) {
						VStack(alignment: .leading, spacing: 2) {
							NxText(food.name, variant: .h2)
							NxText(subtitle, variant: .bodySm, color: .muted)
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
						NxText("Meal", variant: .overline, color: .muted)
						HStack(spacing: 8) {
							ForEach(meals, id: \.self) { option in
								Chip(label: option, selected: meal == option, onSelect: { _ in meal = option })
							}
						}
					}

					VStack(alignment: .leading, spacing: 10) {
						NxText("Serving", variant: .overline, color: .muted)
						ServingStepper(grams: $grams, presets: presets)
					}

					VStack(alignment: .leading, spacing: 10) {
						NxText("This serving adds", variant: .overline, color: .muted)
						Card {
							VStack(spacing: 0) {
								addsRow("Calories", value: "\(NutritionFormat.integer(scaledCalories)) kcal", pct: NutritionFormat.percent(scaledCalories, of: Double(goal?.targetCalories ?? 0)))
								Divider()
								addsRow("Protein", value: NutritionFormat.grams(scaledProtein), pct: NutritionFormat.percent(scaledProtein, of: Double(goal?.targetProtein ?? 0)))
								Divider()
								addsRow("Carbohydrates", value: NutritionFormat.grams(scaledCarbs), pct: NutritionFormat.percent(scaledCarbs, of: Double(goal?.targetCarbohydrates ?? 0)))
								Divider()
								addsRow("Fats", value: NutritionFormat.grams(scaledFats), pct: NutritionFormat.percent(scaledFats, of: Double(goal?.targetFats ?? 0)))
							}
						}
					}

					if let errorMessage {
						NxText(errorMessage, variant: .bodySm, color: .error)
					}
				}
				.padding(24)
			}

			VStack(spacing: 6) {
				NxButton(
					variant: .filled,
					label: "Add to \(meal) · \(NutritionFormat.integer(scaledCalories)) kcal",
					loading: isSaving,
					fullWidth: true,
					action: { Task { await log() } }
				)
				NxText("Logged as an ingredient inside a dish", variant: .caption, color: .subtle)
			}
			.padding(.horizontal, 24)
			.padding(.top, 12)
			.padding(.bottom, 8)
			.background(Colors.background)
			.overlay(alignment: .top) { Rectangle().fill(Colors.separator).frame(height: 1) }
		}
	}

	private var presets: [ServingPreset] {
		if !food.servings.isEmpty {
			return food.servings.map { ServingPreset(label: $0.label, grams: $0.grams) }
		}
		return [
			ServingPreset(label: "100 g", grams: 100),
			ServingPreset(label: "Half", grams: 50),
			ServingPreset(label: "Double", grams: 200)
		]
	}

	private func addsRow(_ label: String, value: String, pct: Int) -> some View {
		HStack {
			NxText(label, variant: .body, weight: .semibold)
			Spacer()
			NxText("\(pct)% of target", variant: .caption, color: .muted)
			NxText(value, variant: .body, weight: .bold)
				.frame(minWidth: 84, alignment: .trailing)
		}
		.padding(.vertical, 12)
	}

	private func log() async {
		guard let diaryId else { onLogged(); return }
		isSaving = true
		errorMessage = nil
		let payload = IngredientLogPayload(
			name: food.name,
			calories: Int(scaledCalories.rounded()),
			protein: Int(scaledProtein.rounded()),
			carbohydrates: Int(scaledCarbs.rounded()),
			fats: Int(scaledFats.rounded()),
			quantity: grams,
			unit: .gram,
			foodId: food.id
		)
		do {
			let mealRecord = try await diaryService.addMeal(diaryId: diaryId, name: meal)
			let dish = try await diaryService.addDish(mealId: mealRecord.id, name: food.name)
			_ = try await diaryService.addIngredient(dishId: dish.id, ingredient: payload)
			await NutritionStore.shared.refreshAfterDiaryChange()
			onLogged()
		} catch {
			errorMessage = error.localizedDescription
		}
		isSaving = false
	}
}

// MARK: - Chip flow

private struct FlowChips: View {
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
