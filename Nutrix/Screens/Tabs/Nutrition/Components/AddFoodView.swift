//
//  AddFoodView.swift
//  Nutrix
//
//  Bottom sheet for logging food. Search/estimate foods, dial servings, stack
//  them in a tray, then log the tray into a meal or save it as a reusable dish.
//

import SwiftUI

struct AddFoodView: View {
	var diaryId: String?
	var initialMeal: String = MealSlot.suggested()

	@Environment(\.dismiss) private var dismiss

	@State private var meal: String
	@State private var tray: [IngredientDraft] = []
	@State private var trayExpanded = false
	@State private var showSavePrompt = false
	@State private var saveName = ""
	@State private var errorMessage: String?
	@State private var isWorking = false

	private let diaryService = NutritionDiaryService()
	private let meals = ["Breakfast", "Lunch", "Dinner", "Snack"]

	init(diaryId: String?, initialMeal: String = MealSlot.suggested()) {
		self.diaryId = diaryId
		self.initialMeal = initialMeal
		_meal = State(initialValue: initialMeal)
	}

	private var trayCalories: Int { tray.reduce(0) { $0 + $1.calories } }

	private var derivedDishName: String {
		guard let first = tray.first else { return "Dish" }
		return tray.count == 1 ? first.name : "\(first.name) +\(tray.count - 1)"
	}

	var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				FoodPicker(
					onPick: { tray.append($0) },
					onClose: { dismiss() }
				)

				if !tray.isEmpty {
					trayBar
				}
				if let errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
						.padding(.horizontal, 24).padding(.bottom, 8)
				}
			}
			.background(Colors.background.ignoresSafeArea())
			.toolbar(.hidden, for: .navigationBar)
			.alert("Save as dish", isPresented: $showSavePrompt) {
				TextField("Dish name", text: $saveName)
				Button("Cancel", role: .cancel) {}
				Button("Save") { Task { await saveAsDish() } }
			} message: {
				Text("Reuse this combination later from My Dishes.")
			}
		}
	}

	private var trayBar: some View {
		VStack(spacing: 10) {
			Button {
				trayExpanded.toggle()
			} label: {
				HStack {
					NxText("\(tray.count) item\(tray.count == 1 ? "" : "s") · \(trayCalories) kcal", variant: .body, weight: .bold)
					Spacer()
					Image(systemName: trayExpanded ? "chevron.down" : "chevron.up")
						.font(.system(size: 13, weight: .bold)).foregroundStyle(Colors.textMuted)
				}
			}
			.buttonStyle(NxPressStyle())

			if trayExpanded {
				VStack(spacing: 0) {
					ForEach(tray) { item in
						HStack {
							VStack(alignment: .leading, spacing: 2) {
								NxText(item.name, variant: .bodySm, weight: .semibold)
								NxText("\(NutritionFormat.integer(item.quantity)) \(item.unit.shortLabel) · \(item.calories) kcal", variant: .caption, color: .muted)
							}
							Spacer()
							Button {
								tray.removeAll { $0.id == item.id }
							} label: {
								Image(systemName: "minus.circle.fill").foregroundStyle(Colors.textMuted)
							}
						}
						.padding(.vertical, 8)
					}
				}
			}

			HStack(spacing: 8) {
				ForEach(meals, id: \.self) { option in
					Chip(label: option, selected: meal == option, onSelect: { _ in meal = option })
				}
			}

			HStack(spacing: 12) {
				NxButton(variant: .filled, label: "Log to \(meal)", loading: isWorking, fullWidth: true) {
					Task { await logTray() }
				}
				NxButton(variant: .outlined, label: "Save as dish", fullWidth: false) {
					saveName = derivedDishName
					showSavePrompt = true
				}
			}
		}
		.padding(16)
		.background(Colors.surface)
		.clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
		.padding(.horizontal, 16)
		.padding(.bottom, 8)
	}

	private func logTray() async {
		guard let diaryId else {
			dismiss()
			return
		}
		isWorking = true
		errorMessage = nil
		do {
			_ = try await diaryService.logDish(
				diaryId: diaryId,
				LogDishPayload(
					mealName: meal,
					templateId: nil,
					dishName: derivedDishName,
					ingredients: tray.map(\.asPayload),
					multiplier: 1
				)
			)
			await NutritionStore.shared.refreshAfterDiaryChange()
			dismiss()
		} catch {
			errorMessage = error.localizedDescription
		}
		isWorking = false
	}

	private func saveAsDish() async {
		let name = saveName.trimmingCharacters(in: .whitespaces)
		guard !name.isEmpty else { return }
		isWorking = true
		errorMessage = nil
		let created = await DishStore.shared.save(name: name, ingredients: tray.map(\.asPayload))
		if created == nil {
			errorMessage = DishStore.shared.errorMessage
		} else {
			dismiss()
		}
		isWorking = false
	}
}
