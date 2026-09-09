//
//  ActivityStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct ActivityStep: View {
	@Binding var value: CustomerActivityLevel

	var body: some View {
		ActivityPicker(value: $value)
	}
}
