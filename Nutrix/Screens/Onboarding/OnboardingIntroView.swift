//
//  OnboardingIntroView.swift
//  Nutrix
//
//  Ports apps/mobile/src/app/(onboarding)/index.tsx.
//

import SwiftUI

struct OnboardingIntroView: View {
    @Binding var path: [AuthRoute]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image("OnboardingHero")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                header

                Spacer()

                VStack(alignment: .leading, spacing: 32) {
                    tagline
                    actions
                }
            }
            .padding(32)
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack {
            Text("NUTRIX")
                .font(.manrope(.extrabold, size: 20))
                .foregroundStyle(Colors.background)
            Spacer()
            Text("V 1.0")
                .font(.manrope(.semibold, size: 10))
                .foregroundStyle(Colors.textMuted)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .overlay(Capsule().stroke(Colors.textMuted, lineWidth: 1))
        }
    }

    private var tagline: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("WELCOME TO NUTRIX")
                .font(.manrope(.extrabold, size: 12))
                .tracking(2)
                .foregroundStyle(Colors.textMuted)

            VStack(alignment: .leading, spacing: 0) {
                Text("IT'S")
                Text("TIME TO")
                Text("CHANGE")
                    .foregroundStyle(Colors.text)
                    .padding(.horizontal, 8)
                    .background(Colors.background)
            }
            .font(.manrope(.extrabold, size: 40))
            .foregroundStyle(Colors.white)

            Text("Track every meal, every set, every step. Your daily plan, built for the work you put in.")
                .font(.manrope(.regular, size: 14))
                .foregroundStyle(Colors.gray)
        }
    }

    private var actions: some View {
        VStack(spacing: 16) {
            NxButton(
                variant: .tinted,
                label: "Get started",
                endIcon: "arrow.right",
                fullWidth: true
            ) { path.append(.signUp) }

            HStack(spacing: 4) {
                NxText("Already a user?", variant: .bodySm, color: .subtle, weight: .medium)
                Button { path.append(.signIn) } label: {
                    NxText("Sign in instead", variant: .bodySm, color: .inverse, weight: .medium)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
