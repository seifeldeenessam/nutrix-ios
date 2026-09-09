//
//  NameStep.swift
//  Nutrix
//
//  Created by Seif Essam on 09/09/2026.
//

import SwiftUI

struct NameStep: View {
	@Binding var value: String
	
	var body: some View {
		VStack {
			NxTextField(text: $value, placeholder: "Enter yout full name")
			Spacer()
		}
		
	}
}
