//
//  PRBadge.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct PRBadge: View {
	var body: some View {
		Text("PR")
			.font(.manrope(.bold, size: 10))
			.tracking(0.5)
			.foregroundStyle(Colors.white)
			.padding(.horizontal, 6)
			.padding(.vertical, 3)
			.background(Colors.black)
			.clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
	}
}

#Preview {
	PRBadge().padding()
}
