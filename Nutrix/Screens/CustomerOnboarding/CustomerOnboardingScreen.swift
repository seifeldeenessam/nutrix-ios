//
//  CustomerOnboardingScreen.swift
//  Nutrix
//
//  Ports apps/mobile/src/app/(onboarding)/(customer)/index.tsx plus all eight
//  step screens. The RN app uses React.lazy per step; here each step is a
//  simple inline ViewBuilder switch — same concept, simpler in Swift.
//

import SwiftUI

struct CustomerOnboardingScreen: View {
    @Environment(AuthStore.self) private var auth
    @State private var model = OnboardingFromStore()
    @State private var step = 0
    @State private var submitLoading = false
    @State private var submitError: String?

    private let totalSteps = 8

    var body: some View {
        OnboardingLayout(
            step: step,
            negativeAction: step == 0 ? .logout : .back,
            hideCTA: step == totalSteps - 1,
            onNext: goNext,
            onBack: goBack,
            onLogout: { auth.clearSession() }
        ) {
            stepBody
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Step body

    @ViewBuilder
    private var stepBody: some View {
        switch step {
        case 0: GoalPicker(value: $model.goal)
        case 1: GenderStep(model: model)
        case 2: BirthdateStep(model: model)
        case 3: HeightStep(model: model)
        case 4: WeightStep(model: model)
        case 5: ActivityPicker(value: $model.activityLevel)
        case 6: LocationStep(model: model)
        default: SummaryStep(model: model, loading: submitLoading, error: submitError, onSubmit: handleSubmit)
        }
    }

    // MARK: - Navigation

    private func goNext() {
        withAnimation(.easeOut(duration: 0.2)) {
            step = min(step + 1, totalSteps - 1)
        }
    }

    private func goBack() {
        withAnimation(.easeOut(duration: 0.2)) {
            step = max(step - 1, 0)
        }
    }

    // MARK: - Submit (step 7 — Summary)

    private func handleSubmit() {
        guard let user = auth.user, !submitLoading else { return }
        submitLoading = true
        submitError = nil
        Task {
            do {
                let payload = CustomerCreatePayload(
                    customer: .init(
                        height: model.height,
                        weight: model.weight,
                        bmi: model.bmi,
                        birthdate: ISO8601DateFormatter().string(from: model.birthdate),
                        gender: model.gender,
                        activityLevel: model.activityLevel,
                        latitude: model.latitude,
                        longitude: model.longitude,
                        userId: user.id
                    ),
                    nutrition: .init(
                        targetCalories: 2000,
                        targetProtein: 200,
                        targetFats: 50,
                        targetCarbohydrates: 200
                    ),
                    physique: .init(kind: model.goal, targetWeight: 75)
                )
                let customer = try await RegisterService().customer(payload)
                var updated = user
                updated.customer = customer
                await MainActor.run {
                    auth.setUser(updated)
                    // RootView will transition to MainTabsView automatically.
                }
            } catch {
                await MainActor.run { submitError = error.localizedDescription }
            }
            await MainActor.run { submitLoading = false }
        }
    }
}

// MARK: - Individual step views

private struct GenderStep: View {
    var model: OnboardingFromStore

    var body: some View {
        HStack(spacing: 12) {
            ForEach([CustomerGender.male, .female], id: \.self) { g in
                let selected = model.gender == g
                Button { model.gender = g } label: {
                    VStack(spacing: 8) {
                        Image(systemName: g == .male ? "mars" : "venus")
                            .font(.system(size: 60))
                            .foregroundStyle(selected ? Colors.white : Colors.grayLight)
                        Text(g == .male ? "Male" : "Female")
                            .font(.manrope(.bold, size: 20))
                            .foregroundStyle(selected ? Colors.white : Colors.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .background(selected ? Colors.surfaceDark : Colors.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        if !selected {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Colors.grayLight, lineWidth: 1)
                        }
                    }
                }
                .buttonStyle(NxPressStyle())
            }
        }
    }
}

private struct BirthdateStep: View {
    var model: OnboardingFromStore

    private var minDate: Date { Calendar.current.date(byAdding: .year, value: -90, to: Date()) ?? Date() }
    private var maxDate: Date { Calendar.current.date(byAdding: .year, value: -13, to: Date()) ?? Date() }

    var body: some View {
        VStack(spacing: 32) {
            DatePicker("", selection: Binding(get: { model.birthdate }, set: { model.birthdate = $0 }),
                       in: minDate...maxDate,
                       displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()

            let age = Calendar.current.dateComponents([.year], from: model.birthdate, to: Date()).year ?? 0
            NxText("You are \(age) years old", variant: .bodySm, weight: .semibold)
        }
    }
}

private struct HeightStep: View {
    var model: OnboardingFromStore

    var body: some View {
        Ruler(value: Binding(get: { model.height }, set: { model.height = $0 }),
              min: 120, max: 220, step: 1, unit: "cm", caption: "CENTIMETERS")
    }
}

private struct WeightStep: View {
    var model: OnboardingFromStore

    var body: some View {
        let heightM = model.height / 100
        let bmi = (model.weight / (heightM * heightM))

        VStack(spacing: 24) {
            Ruler(
                value: Binding(
                    get: { model.weight },
                    set: {
                        model.weight = $0
                        let hm = model.height / 100
                        model.bmi = (model.weight / (hm * hm)).rounded(to: 1)
                    }
                ),
                min: 35, max: 180, step: 0.5, unit: "kg", caption: "KILOGRAMS"
            )
            BMIRange(bmi: bmi)
        }
    }
}

private struct LocationStep: View {
    var model: OnboardingFromStore
    @State private var status: LocationStatus = .idle

    enum LocationStatus { case idle, fetching, fetched }

    var body: some View {
        Group {
            if status == .fetched {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 36, weight: .light))
                        .foregroundStyle(Colors.success)
                    Text("Location found")
                        .font(.manrope(.semibold, size: 16))
                        .foregroundStyle(Colors.success)
                    NxText("Cairo, CA", variant: .bodySm, color: .muted)
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "mappin")
                        .font(.system(size: 40, weight: .light))
                        .foregroundStyle(Colors.textTertiary)
                    Text("Allow location access")
                        .font(.manrope(.semibold, size: 16))
                        .foregroundStyle(Colors.text)
                    NxText("We use your location to suggest nearby coaches.", variant: .bodySm, color: .muted, alignment: .center)
                    NxButton(
                        variant: .outlined,
                        label: "Find my location",
                        disabled: status == .fetching,
                        fullWidth: true
                    ) { findLocation() }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .onAppear { if model.latitude != nil { status = .fetched } }
    }

    private func findLocation() {
        status = .fetching
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            await MainActor.run {
                model.latitude = 40.7484
                model.longitude = -73.9857
                status = .fetched
            }
        }
    }
}

private let activityLabels: [CustomerActivityLevel: String] = [
    .sedentary: "Sedentary",
    .lightlyActive: "Light",
    .moderatelyActive: "Moderate",
    .veryActive: "Very Active",
]

private struct SummaryStep: View {
    var model: OnboardingFromStore
    var loading: Bool
    var error: String?
    var onSubmit: () -> Void

    private var stats: [(String, String)] {
        let age = Calendar.current.dateComponents([.year], from: model.birthdate, to: Date()).year ?? 0
        return [
            ("Gender",   model.gender == .male ? "Male" : "Female"),
            ("Age",      "\(age) yrs"),
            ("Height",   "\(Int(model.height)) cm"),
            ("Weight",   String(format: "%.1f kg", model.weight)),
            ("BMI",      String(format: "%.1f", model.bmi)),
            ("Activity", activityLabels[model.activityLevel] ?? "—"),
        ]
    }

    private let targets: [(String, String)] = [
        ("Target weight", "75 kg"),
        ("Calories", "2000 kcal"),
        ("Protein", "200 gm"),
        ("Fats", "50 gm"),
        ("Carbs", "200 gm"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(stats, id: \.0) { row in statRow(row) }
                    Divider().padding(.vertical, 16)
                    ForEach(targets, id: \.0) { row in statRow(row) }

                    if let error {
                        NxText(error, variant: .caption, color: .error)
                            .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 32)
            }

            NxButton(
                variant: .tinted,
                label: "Finish setup",
                endIcon: "arrow.right",
                loading: loading,
                fullWidth: true,
                action: onSubmit
            )
            .padding(.top, 16)
        }
        .background(Colors.surfaceDark)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
    }

    private func statRow(_ row: (String, String)) -> some View {
        HStack {
            NxText(row.0, variant: .bodySm, color: .muted)
            Spacer()
            NxText(row.1, variant: .bodySm, color: .inverse, weight: .semibold)
        }
    }
}

// MARK: - Helpers

private extension Double {
    func rounded(to places: Int) -> Double {
        let factor = pow(10.0, Double(places))
        return (self * factor).rounded() / factor
    }
}
