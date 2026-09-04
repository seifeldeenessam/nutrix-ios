//
//  OnboardingFromStore.swift
//  Nutrix
//
//  Ports apps/mobile/src/contexts/customer-onboarding.tsx to an @Observable
//  model, with the same fields and default values.
//

import Foundation
import Observation

@Observable
final class OnboardingFromStore {
    var goal: PhysiqueGoalKind = .loseWeight
    var gender: CustomerGender = .male
    var birthdate: Date = OnboardingFromStore.defaultBirthdate()
    var height: Double = 170
    var weight: Double = 70
    var bmi: Double = 22
    var activityLevel: CustomerActivityLevel = .sedentary
    var latitude: Double?
    var longitude: Double?

    static func defaultBirthdate() -> Date {
        Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    }
}
