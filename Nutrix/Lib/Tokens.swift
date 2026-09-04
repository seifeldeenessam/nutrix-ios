//
//  Tokens.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import CoreText
import SwiftUI

enum Colors {
	static let accent = Color(hex: "0A0A0A")
	static let accentDark = Color(hex: "2A2A2A")

	static let error = Color(hex: "FF3B30")
	static let success = Color(hex: "34C759")
	static let warning = Color(hex: "FF9500")
	static let info = Color(hex: "007AFF")

	static let text = Color(hex: "0A0A0A")
	static let textSecondary = Color(hex: "525252")
	static let textTertiary = Color(hex: "737373")
	static let textMuted = Color(hex: "A8A8A8")

	static let background = Color(hex: "FFFFFF")
	static let backgroundAlt = Color(hex: "F2F2F2")
	static let surface = Color(hex: "FAFAFA")
	static let surfaceDark = Color(hex: "171717")
	static let surfaceDarker = Color(hex: "0A0A0A")

	static let black = Color(hex: "0A0A0A")
	static let white = Color(hex: "FFFFFF")

	static let gray = Color(hex: "737373")
	static let grayMid = Color(hex: "A8A8A8")
	static let grayLight = Color(hex: "E5E5E5")

	static let separator = Color(hex: "0A0A0A").opacity(0.08)
}

enum TextWeight {
	case extralight, light, regular, medium, semibold, bold, extrabold

	var manrope: ManropeWeight {
		switch self {
		case .extralight: return .extraLight
		case .light: return .light
		case .regular: return .regular
		case .medium: return .medium
		case .semibold: return .semibold
		case .bold: return .bold
		case .extrabold: return .extrabold
		}
	}
}

enum TextColorRole {
	case `default`, muted, subtle, inverse, error

	var color: Color {
		switch self {
		case .default: return Colors.text
		case .muted: return Colors.textTertiary
		case .subtle: return Colors.textMuted
		case .inverse: return Colors.white
		case .error: return Colors.error
		}
	}
}

enum TextVariant {
	case display, h1, h2, h3, body, bodySm, caption, overline

	var size: CGFloat {
		switch self {
		case .display: return 44
		case .h1: return 32
		case .h2: return 24
		case .h3: return 20
		case .body: return 16
		case .bodySm: return 14
		case .caption: return 12
		case .overline: return 11
		}
	}

	var weight: TextWeight {
		switch self {
		case .display: return .extrabold
		case .h1: return .extrabold
		case .h2: return .bold
		case .h3: return .semibold
		case .body: return .regular
		case .bodySm: return .regular
		case .caption: return .medium
		case .overline: return .semibold
		}
	}

	var uppercase: Bool { self == .overline }
}

enum ManropeWeight: String, CaseIterable {
	case extraLight = "Manrope-ExtraLight"
	case light = "Manrope-Light"
	case regular = "Manrope-Regular"
	case medium = "Manrope-Medium"
	case semibold = "Manrope-SemiBold"
	case bold = "Manrope-Bold"
	case extrabold = "Manrope-ExtraBold"
}

enum Fonts {
	/// Registers every bundled Manrope face. Safe to call more than once.
	static func register() {
		let urls =
			ManropeWeight.allCases.compactMap {
				Bundle.main.url(forResource: $0.rawValue, withExtension: "ttf")
			} as [CFURL]
		CTFontManagerRegisterFontURLs(urls as CFArray, .process, true, nil)
	}
}
