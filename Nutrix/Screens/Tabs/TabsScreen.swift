//
//  TabsScreen.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct TabsScreen: View {
	@Environment(AuthStore.self) private var auth

	var body: some View {
		TabView {
			HomeTab()
				.tabItem { Label("Home", systemImage: "house") }

			NavigationStack {
				NutritionTab()
			}
			.tabItem { Label("Nutrition", systemImage: "fork.knife") }

			NavigationStack {
				ExploreTab()
			}
			.tabItem { Label("Explore", systemImage: "safari") }

			NavigationStack {
				WorkoutTab()
			}
			.tabItem { Label("Workouts", systemImage: "dumbbell") }

			NavigationStack {
				ProfileTab()
			}
			.tabItem { Label("Profile", systemImage: "person") }
		}
		.tint(Colors.accent)
		.colorScheme(.light)
	}
}
