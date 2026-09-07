//
//  FoodSearchRow.swift
//  Nutrix
//
//  One food-database hit: name, source line, macro breakdown, calories, and
//  a round add button that opens the serving sheet.
//

import SwiftUI

struct FoodSearchRow: View {
	var name: String
	var source: String
	var calories: Int
	var protein: Int
	var carbs: Int
	var fats: Int
	var onAdd: () -> Void

	var body: some View {
		HStack(alignment: .top, spacing: 12) {
			VStack(alignment: .leading, spacing: 4) {
				NxText(name, variant: .body, weight: .semibold)
				NxText(source, variant: .caption, color: .muted)
				NxText(
					NutritionFormat.macroLine(p: Double(protein), c: Double(carbs), f: Double(fats)),
					variant: .caption,
					color: .subtle
				)
			}
			Spacer(minLength: 8)
			VStack(alignment: .trailing, spacing: 2) {
				NxText("\(calories)", variant: .h3)
				NxText("KCAL", variant: .overline, color: .subtle)
			}
			Button(action: onAdd) {
				Image(systemName: "plus")
					.font(.system(size: 16, weight: .bold))
					.foregroundStyle(Colors.text)
					.frame(width: 36, height: 36)
					.overlay(Circle().stroke(Colors.grayLight, lineWidth: 1))
			}
			.buttonStyle(NxPressStyle())
		}
		.padding(.vertical, 14)
		.contentShape(Rectangle())
	}
}

#Preview {
	VStack(spacing: 0) {
		FoodSearchRow(name: "Chicken breast, grilled", source: "Generic · per 100 g",
			calories: 165, protein: 31, carbs: 0, fats: 4, onAdd: {})
		Divider()
		FoodSearchRow(name: "Rotisserie chicken", source: "Deli · per 100 g",
			calories: 190, protein: 25, carbs: 1, fats: 9, onAdd: {})
	}
	.padding(24)
}
