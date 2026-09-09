//
//  OnboardingIntro.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct OnboardingIntro: View {
	@Binding var path: [AuthRoute]

	var body: some View {
		ZStack {
			Color.black.ignoresSafeArea()
			
			Image("OnboardingHero")
				.resizable()
				.scaledToFill()
				.ignoresSafeArea()
			
			VStack(alignment: .leading, spacing: 0) {
				OnboardingIntroHeader()
				
				Spacer()
				
				VStack(alignment: .leading, spacing: 32) {
					OnboardingIntroTagline()
					
					NxButton(
						variant: .tinted,
						label: "Get started",
						endIcon: "arrow.right",
						fullWidth: true
					) {
						path.append(.initiate)
					}
				}
			}
			.padding(32)
		}
		.navigationBarBackButtonHidden()
		.toolbar(.hidden, for: .navigationBar)
	}
}
