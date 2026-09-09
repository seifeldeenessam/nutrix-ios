//
//  ManageDishesView.swift
//  Nutrix
//
//  The customer's saved dishes: create, edit, delete, re-sync from the food
//  catalog, and log one into today.
//

import SwiftUI

struct ManageDishesView: View {
	@State private var store = DishStore.shared
	@State private var editorTarget: EditorTarget?
	@State private var logTarget: DishTemplate?

	private enum EditorTarget: Identifiable {
		case new
		case edit(DishTemplate)
		var id: String { if case .edit(let t) = self { return t.id } else { return "new" } }
	}

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				header

				if store.isLoading && store.templates.isEmpty {
					ProgressView().frame(maxWidth: .infinity).padding(.top, 40)
				} else if store.templates.isEmpty {
					emptyState
				} else {
					ForEach(store.templates) { template in
						dishCard(template)
					}
				}

				if let errorMessage = store.errorMessage {
					NxText(errorMessage, variant: .bodySm, color: .error)
				}
			}
			.padding(24)
		}
		.background(Colors.background.ignoresSafeArea())
		.navigationTitle("My Dishes")
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .primaryAction) {
				Button {
					editorTarget = .new
				} label: {
					Image(systemName: "plus")
				}
			}
		}
		.task { await store.load() }
		.sheet(item: $editorTarget) { target in
			switch target {
			case .new:
				DishEditorView(onDone: {})
			case .edit(let template):
				DishEditorView(existing: template, onDone: {})
			}
		}
		.sheet(item: $logTarget) { template in
			LogDishSheet(template: template, onDone: {})
		}
	}

	private var header: some View {
		NxText("Save a combination once, log it into any meal with a single tap.", variant: .bodySm, color: .muted)
	}

	private var emptyState: some View {
		VStack(alignment: .leading, spacing: 12) {
			NxText("No saved dishes yet", variant: .h3)
			NxText("Build one here, or use “Save as dish” from the Add Food sheet or a diary meal.", variant: .bodySm, color: .muted)
			NxButton(variant: .filled, label: "New dish", startIcon: "plus", fullWidth: false) { editorTarget = .new }
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.padding(.top, 24)
	}

	private func dishCard(_ template: DishTemplate) -> some View {
		Card(mode: .elevated) {
			VStack(alignment: .leading, spacing: 10) {
				HStack(alignment: .firstTextBaseline) {
					NxText(template.name, variant: .h3)
					Spacer()
					NxText("\(NutritionFormat.integer(template.macros.calories)) kcal", variant: .bodySm, weight: .semibold)
				}
				NxText(
					"\(template.ingredients.count) ingredient\(template.ingredients.count == 1 ? "" : "s") · " + NutritionFormat.macroLine(p: template.macros.protein, c: template.macros.carbs, f: template.macros.fats),
					variant: .caption,
					color: .muted
				)

				HStack(spacing: 10) {
					NxButton(variant: .filled, size: .sm, label: "Log") { logTarget = template }
					NxButton(variant: .outlined, size: .sm, label: "Edit") { editorTarget = .edit(template) }
					Spacer()
					Menu {
						Button {
							Task { await store.resync(template) }
						} label: {
							Label("Refresh from catalog", systemImage: "arrow.triangle.2.circlepath")
						}
						Button(role: .destructive) {
							Task { await store.remove(template) }
						} label: {
							Label("Delete", systemImage: "trash")
						}
					} label: {
						Image(systemName: "ellipsis.circle").font(.system(size: 18)).foregroundStyle(Colors.textMuted)
					}
				}
			}
		}
	}
}
