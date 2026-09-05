//
//  MainTabsView.swift
//  Nutrix
//
//  Ports apps/mobile/src/app/(main-app)/(tabs)/_layout.tsx + the 5 tab screens.
//  Home / Nutrition / Explore / Workout are centered-title placeholders,
//  matching the RN stubs. Profile has a Logout button.
//

import SwiftUI

struct MainTabsView: View {
    @Environment(AuthStore.self) private var auth

    var body: some View {
        TabView {
            placeholderTab("Home", systemImage: "house")
                .tabItem { Label("Home", systemImage: "house") }

            NavigationStack {
                NutritionTodayView()
            }
                .tabItem { Label("Nutrition", systemImage: "fork.knife") }

            placeholderTab("Explore", systemImage: "safari")
                .tabItem { Label("Explore", systemImage: "safari") }

            NavigationStack {
                WorkoutSessionView()
            }
                .tabItem { Label("Workouts", systemImage: "dumbbell") }

            ProfileTab()
                .tabItem { Label("Profile", systemImage: "person") }
        }
        .tint(Colors.accent)
    }

    private func placeholderTab(_ title: String, systemImage: String) -> some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            NxText(title, variant: .h3)
        }
    }
}

// MARK: - Profile tab

private struct ProfileTab: View {
    @Environment(AuthStore.self) private var auth

    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            VStack(spacing: 24) {
                NxButton(
                    variant: .outlined,
                    label: "Logout",
                    action: { auth.clearSession() }
                )
            }
            .padding(.horizontal, 24)
        }
    }
}
