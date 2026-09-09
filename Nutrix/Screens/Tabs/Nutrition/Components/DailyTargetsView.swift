//
//  DailyTargetsView.swift
//  Nutrix
//
//  Edit the daily calorie / macro / water targets. Values seed from the saved
//  goal; "Recalculate" pulls a fresh derivation without discarding manual edits
//  until the user saves.
//

import SwiftUI

struct DailyTargetsView: View {
	@Environment(\.dismiss) private var dismiss
	@State private var store = NutritionStore.shared

	@State private var calories = 0
	@State private var protein = 0
	@State private var carbs = 0
	@State private var fats = 0
	@State private var water = 0
	@State private var loaded = false
	@State private var isSaving = false
	@State private var isRecalculating = false

	@AppStorage("nutrition.waterUnit") private var waterUnit = "ml"

	private let waterUnitOptions = [
		SegmentedOption(label: "Millilitres", value: "ml"),
		SegmentedOption(label: "Fluid ounces", value: "oz"),
	]

	private var macroCalories: Double {
		Double(protein) * 4 + Double(carbs) * 4 + Double(fats) * 9
	}

	private var reconciliation: String {
		let diff = Int(macroCalories.rounded()) - calories
		if diff == 0 { return "Macros match the calorie target exactly." }
		let direction = diff > 0 ? "over" : "under"
		return "Macros currently total \(NutritionFormat.integer(macroCalories)) kcal — \(abs(diff)) \(direction) the calorie target."
	}

	var body: some View {
		VStack(spacing: 0) {
			ScrollView {
				VStack(alignment: .leading, spacing: 24) {
					header
					derivedCard
					targetsCard
					NxText(reconciliation, variant: .caption, color: .muted)
					waterUnitSection

					if let errorMessage = store.errorMessage {
						NxText(errorMessage, variant: .bodySm, color: .error)
					}
				}
				.padding(24)
			}

			VStack {
				NxButton(variant: .filled, label: "Save targets", loading: isSaving, fullWidth: true) {
					Task { await save() }
				}
			}
			.padding(.horizontal, 24)
			.padding(.top, 12)
			.padding(.bottom, 8)
			.background(Colors.background)
			.overlay(alignment: .top) { Rectangle().fill(Colors.separator).frame(height: 1) }
		}
		.background(Colors.background.ignoresSafeArea())
		.toolbar(.hidden, for: .navigationBar)
		.task {
			await store.loadToday()
			seedFromGoal()
		}
	}

	// MARK: Header

	private var header: some View {
		HStack {
			Button {
				dismiss()
			} label: {
				Image(systemName: "chevron.left")
					.font(.system(size: 18, weight: .semibold))
					.foregroundStyle(Colors.text)
			}
			.buttonStyle(NxPressStyle())
			Spacer()
			NxText("Daily targets", variant: .h3)
			Spacer()
			Button {
				Task { await save() }
			} label: {
				NxText("Save", variant: .body, weight: .bold)
			}
			.buttonStyle(NxPressStyle())
		}
	}

	// MARK: Derived-from

	private var derivedCard: some View {
		Card {
			VStack(alignment: .leading, spacing: 14) {
				NxText("Derived from", variant: .overline, color: .muted)
				NxText(NutritionMock.derivedFrom, variant: .body, weight: .semibold)
				HStack(alignment: .top, spacing: 14) {
					NxButton(
						variant: .outlined,
						size: .sm,
						label: "Recalculate",
						startIcon: "arrow.triangle.2.circlepath",
						loading: isRecalculating,
						action: { Task { await recalculate() } }
					)
					NxText(NutritionMock.recalculateNote, variant: .caption, color: .muted)
				}
			}
		}
	}

	// MARK: Targets

	private var targetsCard: some View {
		Card {
			VStack(spacing: 0) {
				targetRow("Calories", basis: NutritionMock.calorieFormula, unit: "kcal", value: $calories)
				Divider()
				targetRow("Protein", basis: NutritionMock.proteinBasis, unit: "g", value: $protein)
				Divider()
				targetRow("Carbohydrates", basis: NutritionMock.carbBasis, unit: "g", value: $carbs)
				Divider()
				targetRow("Fats", basis: NutritionMock.fatBasis, unit: "g", value: $fats)
				Divider()
				targetRow("Water", basis: NutritionMock.waterBasis, unit: waterUnit, value: $water)
			}
		}
	}

	private func targetRow(_ label: String, basis: String, unit: String, value: Binding<Int>) -> some View {
		HStack(alignment: .center, spacing: 12) {
			VStack(alignment: .leading, spacing: 3) {
				NxText(label, variant: .body, weight: .semibold)
				NxText(basis, variant: .caption, color: .muted)
			}
			Spacer()
			HStack(spacing: 4) {
				TextField("0", value: value, format: .number)
					.keyboardType(.numberPad)
					.multilineTextAlignment(.trailing)
					.font(.manrope(.bold, size: 16))
					.foregroundStyle(Colors.text)
					.frame(width: 64)
				NxText(unit, variant: .caption, color: .muted)
			}
			.padding(.horizontal, 14)
			.padding(.vertical, 10)
			.background(Colors.backgroundAlt)
			.clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
		}
		.padding(.vertical, 14)
	}

	// MARK: Water unit

	private var waterUnitSection: some View {
		VStack(alignment: .leading, spacing: 10) {
			NxText("Water unit", variant: .overline, color: .muted)
			Segmented(options: waterUnitOptions, value: $waterUnit)
			NxText("All entries convert to this unit.", variant: .caption, color: .muted)
		}
	}

	// MARK: Actions

	private func seedFromGoal() {
		guard !loaded, let goal = store.goal else { return }
		calories = goal.targetCalories
		protein = goal.targetProtein
		carbs = goal.targetCarbohydrates
		fats = goal.targetFats
		water = goal.targetWaterIntake ?? 0
		loaded = true
	}

	private func recalculate() async {
		isRecalculating = true
		await store.recalculateGoal()
		loaded = false
		seedFromGoal()
		isRecalculating = false
	}

	private func save() async {
		isSaving = true
		await store.saveGoal(
			NutritionGoalUpdatePayload(
				targetCalories: calories,
				targetProtein: protein,
				targetCarbohydrates: carbs,
				targetFats: fats,
				targetWaterIntake: water
			)
		)
		isSaving = false
		if store.errorMessage == nil { dismiss() }
	}
}

#Preview {
	NavigationStack { DailyTargetsView() }
}
