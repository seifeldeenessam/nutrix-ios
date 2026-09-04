//
//  LoadingOverlay.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/loading-overlay/index.tsx.
//

import SwiftUI

struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            ProgressView()
        }
    }
}
