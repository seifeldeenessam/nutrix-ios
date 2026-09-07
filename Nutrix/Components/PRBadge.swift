//
//  PRBadge.swift
//  Nutrix
//
//  Small solid "PR" marker shown next to a set or exercise that set a record.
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
