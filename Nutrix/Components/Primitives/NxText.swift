//
//  Text.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

/// A styled text label mirroring the RN `<Text>` primitive.
struct NxText: View {
	private let content: String
	var variant: TextVariant = .body
	var color: TextColorRole = .default
	var weight: TextWeight?
	var lineHeight: CGFloat?
	var tracking: CGFloat?
	var sizeOverride: CGFloat?
	var alignment: TextAlignment = .leading

	init(
		_ content: String,
		variant: TextVariant = .body,
		color: TextColorRole = .default,
		weight: TextWeight? = nil,
		lineHeight: CGFloat? = nil,
		tracking: CGFloat? = nil,
		sizeOverride: CGFloat? = nil,
		alignment: TextAlignment = .leading
	) {
		self.content = content
		self.variant = variant
		self.color = color
		self.weight = weight
		self.lineHeight = lineHeight
		self.tracking = tracking
		self.sizeOverride = sizeOverride
		self.alignment = alignment
	}

	var body: some View {
		let resolvedWeight = weight ?? variant.weight
		let size = sizeOverride ?? variant.size
		let display = variant.uppercase ? content.uppercased() : content

		Text(display)
			.font(Font.custom(resolvedWeight.manrope.rawValue, size: size))
			.foregroundStyle(color.color)
			.tracking(tracking ?? 0)
			.multilineTextAlignment(alignment)
			.lineSpacing(lineSpacingValue(for: size))
	}

	private func lineSpacingValue(for size: CGFloat) -> CGFloat {
		guard let lineHeight else { return 0 }
		return max(0, lineHeight - size)
	}
}
