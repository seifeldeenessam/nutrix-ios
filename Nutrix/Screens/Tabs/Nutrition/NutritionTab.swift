//
//  NutritionTab.swift
//  Nutrix
//
//  Nutrition tab landing screen: calorie budget ring, macro dials, water, and
//  the day's diary grouped by meal.
//

import SwiftUI

struct NutritionTab: View {
	private struct AddFoodTarget: Identifiable {
		var meal: String
		var id: String { meal }
	}

	@State private var store = NutritionStore.shared
	@State private var addFoodTarget: AddFoodTarget?
	@State private var showTrend = false
	@State private var showTargets = false
	@State private var showDishes = false
	@State private var saveDishFrom: NutritionDiaryMeal?
	@State private var saveDishName = ""

	private var totals: MacroTotals { store.todayDiary?.dayTotals ?? MacroTotals() }
	private var water: Double { store.todayDiary?.waterTotal ?? 0 }
	private var hasLogged: Bool { store.todayDiary?.hasAnythingLogged ?? false }

	private var targetCalories: Double { Double(store.goal?.targetCalories ?? 0) }
	private var targetWater: Double { Double(store.goal?.targetWaterIntake ?? 0) }

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 28) {
				header
				heroSection
				macroRow
				diarySection
				waterCard

				if let errorMessage = store.errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.toolbar(.hidden, for: .navigationBar)
		.task { await store.loadToday() }
		.sheet(item: $addFoodTarget) { target in
			AddFoodView(diaryId: store.todayDiary?.id, initialMeal: target.meal)
		}
		.navigationDestination(isPresented: $showTrend) { NutritionTrendView() }
		.navigationDestination(isPresented: $showTargets) { DailyTargetsView() }
		.navigationDestination(isPresented: $showDishes) { ManageDishesView() }
		.safeAreaInset(edge: .bottom) { bottomBar }
		.alert("Save as dish", isPresented: Binding(get: { saveDishFrom != nil }, set: { if !$0 { saveDishFrom = nil } })) {
			TextField("Dish name", text: $saveDishName)
			Button("Cancel", role: .cancel) { saveDishFrom = nil }
			Button("Save") {
				if let meal = saveDishFrom {
					let payload = meal.ingredients.map { i in
						IngredientLogPayload(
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
					let name = saveDishName
					Task { await DishStore.shared.save(name: name, ingredients: payload) }
				}
				saveDishFrom = nil
			}
		} message: {
			Text("Reuse this meal's items as a saved dish.")
		}
	}

	// MARK: Header

	private var todayLabel: String {
		Date.now.formatted(.dateTime.weekday(.wide).month().day())
	}

	private var header: some View {
		HStack(alignment: .firstTextBaseline, spacing: 16) {
			VStack(alignment: .leading, spacing: 2) {
				NxText("Nutrition", variant: .h1)
				NxText(todayLabel, variant: .bodySm, color: .muted)
			}

			Spacer()

			Menu {
				Button {
					showDishes = true
				} label: {
					Label("My dishes", systemImage: "fork.knife")
				}
				Button {
					showTrend = true
				} label: {
					Label("Nutrition trends", systemImage: "chart.line.uptrend.xyaxis")
				}
				Button {
					showTargets = true
				} label: {
					Label("Manage targets", systemImage: "slider.horizontal.3")
				}
			} label: {
				Image(systemName: "ellipsis")
					.font(.system(size: 18, weight: .semibold))
					.foregroundStyle(Colors.text)
			}
		}
	}

	// MARK: Hero

	private var heroSection: some View {
		HStack(alignment: .center, spacing: 20) {
			CalorieRing(eaten: totals.calories, target: targetCalories, burned: hasLogged ? NutritionMock.burnedCalories : 0)

			if hasLogged {
				VStack(alignment: .leading, spacing: 0) {
					statRow("EATEN", NutritionFormat.integer(totals.calories))
					Divider()
					statRow("TARGET", NutritionFormat.integer(targetCalories))
					Divider()
					statRow("BURNED", "+ \(NutritionFormat.integer(NutritionMock.burnedCalories))")
					NxText(
						NutritionMock.paceLine(eaten: totals.calories, target: targetCalories),
						variant: .caption,
						color: .subtle
					)
					.padding(.top, 10)
				}
			} else {
				VStack(alignment: .leading, spacing: 6) {
					NxText(NutritionMock.emptyStateTitle, variant: .h3)
					NxText(NutritionMock.emptyStateBody, variant: .bodySm, color: .muted)
				}
			}
		}
	}

	private func statRow(_ label: String, _ value: String) -> some View {
		HStack {
			NxText(label, variant: .overline, color: .muted)
			Spacer()
			NxText(value, variant: .body, weight: .bold)
		}
		.padding(.vertical, 10)
	}

	// MARK: Macros

	private var macroRow: some View {
		HStack(spacing: 32) {
			MacroRing(label: "Protein", current: totals.protein, target: Double(store.goal?.targetProtein ?? 0))
			MacroRing(label: "Carbs", current: totals.carbs, target: Double(store.goal?.targetCarbohydrates ?? 0))
			MacroRing(label: "Fats", current: totals.fats, target: Double(store.goal?.targetFats ?? 0), ticked: true)
		}
		.frame(maxWidth: .infinity)
	}

	// MARK: Water

	private var waterCard: some View {
		WaterCard(
			current: water,
			target: targetWater,
			unitLabel: "ml",
			quickAdd: 250,
			glassSize: 528,
			onAdd: { Task { await store.logWater(amount: 250) } }
		)
	}

	// MARK: Diary

	private var diarySection: some View {
		let meals = store.todayDiary?.groupedMeals ?? []

		return VStack(alignment: .leading, spacing: 12) {
			HStack {
				NxText("Diary", variant: .overline, color: .muted)
				Spacer()
				if !meals.isEmpty {
					NxText(
						"\(meals.count) meal\(meals.count == 1 ? "" : "s") · \(store.todayDiary?.itemCount ?? 0) items",
						variant: .caption,
						color: .muted
					)
				}
			}

			if meals.isEmpty {
				startAMeal
			} else {
				ForEach(meals) { meal in
					DiaryMealCard(
						meal: meal,
						time: NutritionMock.mealTime(for: meal.name),
						onSaveAsDish: {
							saveDishName = meal.name
							saveDishFrom = meal
						}
					)
				}
			}
		}
	}

	private var startAMeal: some View {
		VStack(alignment: .leading, spacing: 16) {
			NxText("Start a meal", variant: .overline, color: .subtle)
			ScrollView(.horizontal, showsIndicators: false) {
				HStack(spacing: 10) {
					ForEach(["Breakfast", "Lunch", "Dinner", "Snack"], id: \.self) { meal in
						Button {
							addFoodTarget = AddFoodTarget(meal: meal)
						} label: {
							HStack(spacing: 6) {
								Image(systemName: "plus").font(.system(size: 13, weight: .bold))
								Text(meal).font(.manrope(.medium, size: 14))
							}
							.foregroundStyle(Colors.text)
							.padding(.horizontal, 16)
							.padding(.vertical, 10)
							.overlay(Capsule().stroke(Colors.grayLight, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
						}
						.buttonStyle(NxPressStyle())
					}
				}
			}

			Button {
				showTargets = true
			} label: {
				HStack(spacing: 12) {
					Image(systemName: "target")
						.font(.system(size: 18, weight: .medium))
						.foregroundStyle(Colors.text)
					VStack(alignment: .leading, spacing: 2) {
						NxText("Targets from your onboarding", variant: .body, weight: .semibold)
						NxText("\(NutritionFormat.integer(targetCalories)) kcal · \(NutritionMock.targetsSetNote)", variant: .caption, color: .muted)
					}
					Spacer()
					Image(systemName: "chevron.right")
						.font(.system(size: 14, weight: .semibold))
						.foregroundStyle(Colors.textMuted)
				}
				.padding(16)
				.background(Colors.surface)
				.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
			}
			.buttonStyle(NxPressStyle())
		}
	}

	// MARK: Bottom bar

	private var bottomBar: some View {
		HStack {
			NxButton(variant: .filled, label: "Add food", startIcon: "plus", fullWidth: true) {
				addFoodTarget = AddFoodTarget(meal: MealSlot.suggested())
			}
		}
		.padding(.horizontal, 24)
		.padding(.top, 12)
		.padding(.bottom, 8)
		.background(Colors.background)
		.overlay(alignment: .top) {
			Rectangle().fill(Colors.separator).frame(height: 1)
		}
	}
}

#Preview {
	NavigationStack {
		NutritionTab()
	}
}
