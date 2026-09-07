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
	@State private var results: [FoodSearchResult] = []
	@State private var isSearching = false
	@State private var errorMessage: String?
	@State private var selected: FoodSearchResult?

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

				if isSearching {
					ProgressView().frame(maxWidth: .infinity).padding(.top, 24)
				} else if !results.isEmpty {
					HStack {
						NxText("\(results.count) result\(results.count == 1 ? "" : "s")", variant: .overline, color: .muted)
						Spacer()
						NxText("per serving", variant: .caption, color: .subtle)
					}
					VStack(spacing: 0) {
						ForEach(Array(results.enumerated()), id: \.offset) { index, food in
							if index > 0 { Rectangle().fill(Colors.separator).frame(height: 1) }
							FoodSearchRow(
								name: food.name,
								source: "Generic · per \(NutritionFormat.integer(food.quantity)) \(food.unit.shortLabel)",
								calories: food.calories,
								protein: food.protein,
								carbs: food.carbohydrates,
								fats: food.fats,
								onAdd: { selected = food }
							)
						}
					}
				} else if let errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}

				VStack(alignment: .leading, spacing: 12) {
					NxText("Recent", variant: .overline, color: .muted)
					FlowChips(labels: NutritionMock.recentSearches) { label in
						query = label
						runSearch()
					}
				}
				.padding(.top, 4)
			}
			.padding(24)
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

	private func runSearch() {
		let trimmed = query.trimmingCharacters(in: .whitespaces)
		guard !trimmed.isEmpty else { return }
		isSearching = true
		errorMessage = nil
		Task {
			do {
				// TODO(api): endpoint returns one match; wrap until it returns a list.
				let match = try await nutritionService.searchFood(trimmed)
				results = [match]
			} catch {
				results = []
				errorMessage = error.localizedDescription
			}
			isSearching = false
		}
	}
}

// MARK: - Serving detail

private struct ServingDetail: View {
	var food: FoodSearchResult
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

	init(food: FoodSearchResult, initialMeal: String, diaryId: String?, onBack: @escaping () -> Void, onLogged: @escaping () -> Void) {
		self.food = food
		self.initialMeal = initialMeal
		self.diaryId = diaryId
		self.onBack = onBack
		self.onLogged = onLogged
		_meal = State(initialValue: initialMeal)
		_grams = State(initialValue: food.quantity > 0 ? food.quantity : 100)
	}

	private var factor: Double { food.quantity > 0 ? grams / food.quantity : 0 }
	private var scaledCalories: Double { Double(food.calories) * factor }
	private var scaledProtein: Double { Double(food.protein) * factor }
	private var scaledCarbs: Double { Double(food.carbohydrates) * factor }
	private var scaledFats: Double { Double(food.fats) * factor }

	private var goal: NutritionGoal? { NutritionStore.shared.goal }

	var body: some View {
		VStack(spacing: 0) {
			ScrollView {
				VStack(alignment: .leading, spacing: 24) {
					HStack(alignment: .top) {
						VStack(alignment: .leading, spacing: 2) {
							NxText(food.name, variant: .h2)
							NxText("Generic · database entry", variant: .bodySm, color: .muted)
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
		let base = food.quantity > 0 ? food.quantity : 100
		return [
			ServingPreset(label: "\(NutritionFormat.integer(base)) \(food.unit.shortLabel)", grams: base),
			ServingPreset(label: "Half", grams: base / 2),
			ServingPreset(label: "Double", grams: base * 2)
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
		let scaled = FoodSearchResult(
			name: food.name,
			calories: Int(scaledCalories.rounded()),
			protein: Int(scaledProtein.rounded()),
			carbohydrates: Int(scaledCarbs.rounded()),
			fats: Int(scaledFats.rounded()),
			quantity: grams,
			unit: food.unit
		)
		do {
			let mealRecord = try await diaryService.addMeal(diaryId: diaryId, name: meal)
			let dish = try await diaryService.addDish(mealId: mealRecord.id, name: food.name)
			_ = try await diaryService.addIngredient(dishId: dish.id, ingredient: scaled)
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
