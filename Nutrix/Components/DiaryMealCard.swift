//
//  DiaryMealCard.swift
//  Nutrix
//
//  One meal in the diary: a header with the logged time and calorie total,
//  then a row per ingredient with its serving and macro breakdown.
//

import SwiftUI

struct DiaryMealCard: View {
	var meal: NutritionDiaryMeal
	var time: String
	var onTapItem: (NutritionDiaryMealDishIngredient) -> Void = { _ in }

	private var items: [NutritionDiaryMealDishIngredient] { meal.ingredients }

	var body: some View {
		Card(mode: .elevated) {
			VStack(spacing: 0) {
				HStack(alignment: .firstTextBaseline) {
					NxText(meal.name, variant: .h3)
					Spacer()
					NxText(time, variant: .caption, color: .muted)
					NxText("\(NutritionFormat.integer(meal.macros.calories)) kcal", variant: .bodySm, weight: .semibold)
				}
				.padding(.bottom, 12)

				ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
					if index > 0 {
						Rectangle().fill(Colors.separator).frame(height: 1)
					}
					Button { onTapItem(item) } label: {
						row(item)
					}
					.buttonStyle(NxPressStyle())
				}
			}
		}
	}

	private func row(_ item: NutritionDiaryMealDishIngredient) -> some View {
		HStack(alignment: .firstTextBaseline, spacing: 12) {
			VStack(alignment: .leading, spacing: 3) {
				NxText(item.name, variant: .body, weight: .semibold)
				NxText(
					"\(NutritionFormat.integer(item.quantity)) \(item.unit.shortLabel) · " +
						NutritionFormat.macroLine(p: Double(item.protein), c: Double(item.carbohydrates), f: Double(item.fats)),
					variant: .caption,
					color: .muted
				)
			}
			Spacer(minLength: 8)
			NxText("\(item.calories)", variant: .body, weight: .semibold)
		}
		.padding(.vertical, 12)
		.contentShape(Rectangle())
	}
}

extension IngredientUnit {
	/// Short display suffix for diary rows: "g", "ml", "oz", "tbsp"…
	var shortLabel: String {
		switch self {
			case .gram: return "g"
			case .milliliter: return "ml"
			case .ounce: return "oz"
			case .tablespoon: return "tbsp"
			case .teaspoon: return "tsp"
			case .cup: return "cup"
			case .piece: return "pc"
			case .pack: return "pack"
		}
	}
}

#Preview {
	DiaryMealCard(
		meal: NutritionDiaryMeal(
			id: "1", name: "Breakfast", diaryId: "d", createdAt: "", updatedAt: "",
			dishes: [
				NutritionDiaryMealDish(
					id: "dish", name: "Greek yogurt bowl", mealId: "1", createdAt: "", updatedAt: "",
					ingredients: [
						NutritionDiaryMealDishIngredient(
							id: "i1", name: "Greek yogurt bowl", calories: 312, protein: 24,
							carbohydrates: 31, fats: 9, quantity: 250, unit: .gram, dishId: "dish",
							createdAt: "", updatedAt: ""
						),
						NutritionDiaryMealDishIngredient(
							id: "i2", name: "Black coffee", calories: 5, protein: 0,
							carbohydrates: 1, fats: 0, quantity: 240, unit: .milliliter, dishId: "dish",
							createdAt: "", updatedAt: ""
						)
					]
				)
			]
		),
		time: "07:20"
	)
	.padding(24)
}
