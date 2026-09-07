	//
	//  HomeTab.swift
	//  Nutrix
	//
	//  Created by Seif Essam on 04/09/2026.
	//

import SwiftUI

struct HomeTab: View {
	@Environment(AuthStore.self) private var auth
	
	var body: some View {
		ZStack {
			Colors.background.ignoresSafeArea()
			NxText("Home", variant: .h3)
		}
	}
}

#Preview {
	ProfileTab()
}
