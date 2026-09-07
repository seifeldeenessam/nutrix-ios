//
//  OnboardingCustomerStore.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import Foundation
import Observation

@Observable
final class OnboardingCustomerStore {
    var goal: PhysiqueGoalKind = .loseWeight
    var gender: CustomerGender = .male
    var birthdate: Date = OnboardingCustomerStore.defaultBirthdate()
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
