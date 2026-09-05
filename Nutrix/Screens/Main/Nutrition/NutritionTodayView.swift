//
//  NutritionTodayView.swift
//  Nutrix
//

import SwiftUI

struct NutritionTodayView: View {
	@State private var store = NutritionStore.shared
	@State private var showAddFood = false
	@State private var showTrend = false

	private var totals: (calories: Double, protein: Double, carbs: Double, fats: Double, water: Double) {
		let ingredients = store.todayDiary?.meals.flatMap { $0.dishes.flatMap(\.ingredients) } ?? []
		let water = store.todayDiary?.waters.reduce(0.0) { $0 + $1.amount } ?? 0
		return (
			ingredients.reduce(0.0) { $0 + Double($1.calories) },
			ingredients.reduce(0.0) { $0 + Double($1.protein) },
			ingredients.reduce(0.0) { $0 + Double($1.carbohydrates) },
			ingredients.reduce(0.0) { $0 + Double($1.fats) },
			water
		)
	}

	var body: some View {
		ScrollView {
			VStack(spacing: 24) {
				HStack(spacing: 16) {
					MacroRing(label: "Calories", current: totals.calories, target: Double(store.goal?.targetCalories ?? 0), color: Colors.accent)
					MacroRing(label: "Protein", current: totals.protein, target: Double(store.goal?.targetProtein ?? 0), color: Colors.info)
					MacroRing(label: "Carbs", current: totals.carbs, target: Double(store.goal?.targetCarbohydrates ?? 0), color: Colors.warning)
					MacroRing(label: "Fats", current: totals.fats, target: Double(store.goal?.targetFats ?? 0), color: Colors.error)
				}

				Card {
					VStack(alignment: .leading, spacing: 12) {
						NxText("Water", variant: .h3)
						NxText("\(Int(totals.water)) / \(store.goal?.targetWaterIntake ?? 0) ml", variant: .body, color: .muted)
					}
				}

				HStack(spacing: 12) {
					NxButton(variant: .filled, label: "Add Food", fullWidth: true, action: { showAddFood = true })
					NxButton(variant: .outlined, label: "Trend", fullWidth: true, action: { showTrend = true })
				}

				if let errorMessage = store.errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.task { await store.loadToday() }
		.sheet(isPresented: $showAddFood) {
			AddFoodView(diaryId: store.todayDiary?.id)
		}
		.navigationDestination(isPresented: $showTrend) {
			NutritionTrendView()
		}
	}
}
