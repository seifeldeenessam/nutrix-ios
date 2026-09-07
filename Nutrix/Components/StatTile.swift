//
//  StatTile.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct StatTile: View {
	var label: String
	var value: String
	var unit: String

	var body: some View {
		VStack(alignment: .leading, spacing: 6) {
			NxText(label, variant: .overline, color: .muted)
			NxText(value, variant: .h1)
				.minimumScaleFactor(0.6)
				.lineLimit(1)
			NxText(unit, variant: .caption, color: .muted)
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.padding(16)
		.background(Colors.backgroundAlt)
		.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
	}
}

#Preview {
	HStack(spacing: 12) {
		StatTile(label: "Sessions", value: "3", unit: "this week")
		StatTile(label: "Volume", value: "21.3k", unit: "kg lifted")
		StatTile(label: "Streak", value: "4", unit: "weeks")
	}
	.padding(24)
}
