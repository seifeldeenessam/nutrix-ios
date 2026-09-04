//
//  OnboardingLayout.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/onboarding/layout/index.tsx.
//  Wraps each step with: progress bar header, step overline + title + description,
//  the step body, and a "Continue" CTA (hidden on the summary step).
//

import SwiftUI

private let stepInfo: [(title: String, description: String?)] = [
    ("What's your primary goal",        "We'll calibrate daily calories and macros to match"),
    ("What's your gender",              "Used to estimate your basal metabolic rate"),
    ("When were you born",              "Used to set age-appropriate targets"),
    ("How tall are you",                nil),
    ("What's your weight",              nil),
    ("How active are you, day-to-day",  "Excluding workouts — we'll add those separately"),
    ("Where are you",                   "Optional. Powers nearby gyms, weather forecasts, and outdoor route tracking"),
    ("You are all set",                 "Here's a summary of your profile."),
]

private let totalSteps = stepInfo.count

enum NegativeAction { case logout, back }

struct OnboardingLayout<Content: View>: View {
    var step: Int
    var negativeAction: NegativeAction = .back
    var hideCTA: Bool = false
    var onNext: () -> Void
    var onBack: () -> Void
    var onLogout: () -> Void
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // ── Header row ──────────────────────────────────────────────────
            HStack(spacing: 16) {
                NxButton(
                    variant: .outlined,
                    size: .iconSm,
                    startIcon: negativeAction == .logout
                        ? "rectangle.portrait.and.arrow.right"
                        : "arrow.left"
                ) {
                    if negativeAction == .logout { onLogout() } else { onBack() }
                }

                HStack(spacing: 6) {
                    ForEach(0..<totalSteps, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 999, style: .continuous)
                            .fill(i <= step ? Colors.text : Colors.grayLight)
                            .frame(maxWidth: .infinity)
                            .frame(height: 3)
                    }
                }

                // Spacer icon button to balance the header (matches RN layout)
                Color.clear.frame(width: 40, height: 40)
            }

            // ── Step label + title + description ────────────────────────────
            VStack(alignment: .leading, spacing: 6) {
                NxText("STEP \(step + 1) OF \(totalSteps)", variant: .overline, color: .subtle)
                Text(stepInfo[step].title)
                    .font(.manrope(.extrabold, size: 32))
                    .foregroundStyle(Colors.text)
                    .tracking(-0.8)
                if let desc = stepInfo[step].description {
                    NxText(desc, variant: .bodySm, color: .muted)
                }
            }

            // ── Step body ────────────────────────────────────────────────────
            VStack {
                content()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // ── CTA ──────────────────────────────────────────────────────────
            if !hideCTA {
                NxButton(label: "Continue", endIcon: "arrow.right", fullWidth: true, action: onNext)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Colors.background.ignoresSafeArea())
    }
}
