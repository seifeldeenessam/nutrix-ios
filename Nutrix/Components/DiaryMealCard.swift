//
//  DiaryMealCard.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct DiaryMealCard: View {
	var meal: NutritionDiaryMeal
	var time: String
	var onTapItem: (NutritionDiaryMealDishIngredient) -> Void = { _ in }
	var onSaveAsDish: () -> Void = {}

	/// Dishes that actually carry ingredients, in logged order.
	private var dishes: [NutritionDiaryMealDish] {
		meal.dishes.filter { !$0.ingredients.isEmpty }
	}

	var body: some View {
		Card(mode: .elevated) {
			VStack(spacing: 0) {
				HStack(alignment: .firstTextBaseline) {
					NxText(meal.name, variant: .h3)
					Spacer()
					NxText(time, variant: .caption, color: .muted)
					NxText("\(NutritionFormat.integer(meal.macros.calories)) kcal", variant: .bodySm, weight: .semibold)
					Menu {
						Button {
							onSaveAsDish()
						} label: {
							Label("Save as dish", systemImage: "square.stack.3d.up")
						}
					} label: {
						Image(systemName: "ellipsis").font(.system(size: 14, weight: .bold)).foregroundStyle(Colors.textMuted)
					}
				}
				.padding(.bottom, 12)

				ForEach(Array(dishes.enumerated()), id: \.element.id) { index, dish in
					if index > 0 {
						Rectangle().fill(Colors.separator).frame(height: 1)
					}
					dishBlock(dish)
				}
			}
		}
	}

	/// A dish reads as a single line when its one ingredient just echoes the
	/// dish name (the common "logged one food" case); otherwise it gets a
	/// labeled header with its ingredients grouped beneath.
	@ViewBuilder
	private func dishBlock(_ dish: NutritionDiaryMealDish) -> some View {
		if dish.ingredients.count == 1, dish.ingredients[0].name == dish.name {
			ingredientButton(dish.ingredients[0])
		} else {
			VStack(alignment: .leading, spacing: 0) {
				HStack(alignment: .firstTextBaseline) {
					NxText(dish.name, variant: .bodySm, weight: .bold)
					Spacer(minLength: 8)
					NxText("\(NutritionFormat.integer(dish.macros.calories)) kcal", variant: .caption, color: .muted)
				}
				.padding(.top, 12)
				.padding(.bottom, 2)

				ForEach(dish.ingredients) { item in
					ingredientButton(item)
						.padding(.leading, 12)
				}
			}
		}
	}

	private func ingredientButton(_ item: NutritionDiaryMealDishIngredient) -> some View {
		Button {
			onTapItem(item)
		} label: {
			row(item)
		}
		.buttonStyle(NxPressStyle())
	}

	private func row(_ item: NutritionDiaryMealDishIngredient) -> some View {
		HStack(alignment: .firstTextBaseline, spacing: 12) {
			VStack(alignment: .leading, spacing: 3) {
				NxText(item.name, variant: .body, weight: .semibold)
				NxText(
					"\(NutritionFormat.integer(item.quantity)) \(item.unit.shortLabel) · " + NutritionFormat.macroLine(p: Double(item.protein), c: Double(item.carbohydrates), f: Double(item.fats)),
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
		case .liter: return "L"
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
			id: "1",
			name: "Breakfast",
			diaryId: "d",
			createdAt: "",
			updatedAt: "",
			dishes: [
				NutritionDiaryMealDish(
					id: "dish",
					name: "Greek yogurt bowl",
					mealId: "1",
					createdAt: "",
					updatedAt: "",
					ingredients: [
						NutritionDiaryMealDishIngredient(
							id: "i1",
							name: "Greek yogurt bowl",
							calories: 312,
							protein: 24,
							carbohydrates: 31,
							fats: 9,
							quantity: 250,
							unit: .gram,
							dishId: "dish",
							createdAt: "",
							updatedAt: ""
						),
						NutritionDiaryMealDishIngredient(
							id: "i2",
							name: "Black coffee",
							calories: 5,
							protein: 0,
							carbohydrates: 1,
							fats: 0,
							quantity: 240,
							unit: .milliliter,
							dishId: "dish",
							createdAt: "",
							updatedAt: ""
						),
					]
				)
			]
		),
		time: "07:20"
	)
	.padding(24)
}
